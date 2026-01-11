import { logger } from './logger';
import { tracer } from './tracer';
import { supabaseService } from './supabaseService';
import { demoDataProvider } from './demoData';
import type {
  ClientStats,
  BranchAnomaly,
  ValidationMetric,
  TrackingData,
  FatcaStats,
  PaginatedResponse
} from '../types/global';

interface FatcaIndicators {
  [key: string]: any;
}

const API_BASE_URL = (import.meta.env.VITE_SPRING_BOOT_URL || 'http://localhost:8080') + '/api';
const isDemoMode = import.meta.env.VITE_DEMO_MODE === 'true';

class DatabaseService {
  private static instance: DatabaseService;
  private cache: Map<string, { data: any; ts: number }> = new Map();
  private readonly cacheTTL = 5 * 60 * 1000; // 5 minutes
  private readonly useCache = true;
  private loadingPromises: Map<string, Promise<any>> = new Map();
  private retryCount: Map<string, number> = new Map();
  private activeRequests: Map<string, boolean> = new Map();
  private requestQueue: Map<string, any> = new Map();
  private abortControllers: Map<string, AbortController> = new Map();

  private constructor() {
    tracer.info('database', 'Database service initialized (Production Mode)');
  }

  public static getInstance(): DatabaseService {
    if (!DatabaseService.instance) {
      DatabaseService.instance = new DatabaseService();
    }
    return DatabaseService.instance;
  }

  private setCache(key: string, data: any): void {
    if (this.useCache) {
      this.cache.set(key, { data, ts: Date.now() });
    }
  }

  private getCache<T>(key: string): T | null {
    if (!this.useCache) return null;

    const cached = this.cache.get(key);
    if (!cached) return null;

    if (Date.now() - cached.ts > this.cacheTTL) {
      this.cache.delete(key);
      return null;
    }

    return cached.data as T;
  }

  private async fetchApi<T>(
      endpoint: string,
      options: RequestInit = {},
      queryParams: Record<string, any> = {},
      useCache: boolean = true,
      throwOnError: boolean = true
  ): Promise<T> {
    const cacheKey = `${endpoint}:${JSON.stringify(queryParams)}`;

    if (useCache) {
      const cached = this.getCache<T>(cacheKey);
      if (cached !== null) {
        return cached;
      }
    }

    const queryString = Object.keys(queryParams).length > 0
        ? '?' + new URLSearchParams(
        Object.entries(queryParams)
            .filter(([_, v]) => v !== undefined && v !== null)
            .map(([k, v]) => [k, String(v)])
    ).toString()
        : '';

    const url = `${API_BASE_URL}${endpoint}${queryString}`;

    const response = await fetch(url, {
      ...options,
      credentials: 'include',
      headers: {
        'Content-Type': 'application/json',
        ...options.headers,
      },
    });

    if (!response.ok && throwOnError) {
      throw new Error(`API request failed: ${response.statusText}`);
    }

    const data = await response.json();

    if (useCache) {
      this.setCache(cacheKey, data);
    }

    return data as T;
  }

  public async getClientStats(): Promise<ClientStats> {
    try {
      tracer.info('database', 'Getting client stats');

      const data = await this.fetchApi<ClientStats>('/stats/clients');
      tracer.info('database', 'Client stats retrieved successfully');
      return data;
    } catch (error) {
      tracer.error('database', 'Failed to get client stats', { error });
      logger.error('api', 'Failed to get client stats', { error });
      throw error;
    }
  }

  public async getValidationMetrics(): Promise<ValidationMetric[]> {
    try {
      tracer.info('database', 'Getting validation metrics');

      const data = await this.fetchApi<ValidationMetric[]>('/stats/validation-metrics');
      tracer.info('database', 'Validation metrics retrieved successfully', { count: data?.length || 0 });
      return Array.isArray(data) ? data : [];
    } catch (error) {
      tracer.error('database', 'Failed to get validation metrics', { error });
      logger.error('api', 'Failed to get validation metrics', { error });
      throw error;
    }
  }

  public async getFatcaStats(clientType: string = 'all'): Promise<FatcaStats> {
    try {
      tracer.info('database', 'Getting FATCA stats', { clientType });

      const data = await this.fetchApi<FatcaStats>('/fatca/stats', {}, { clientType });
      tracer.info('database', 'FATCA stats retrieved successfully');
      return data;
    } catch (error) {
      tracer.error('database', 'Failed to get FATCA stats', { error, clientType });
      logger.error('api', 'Failed to get FATCA stats', { error });
      throw error;
    }
  }

  public async getInstitutionalAnomalies(
      page: number = 1,
      limit: number = 10,
      filters?: Record<string, any>
  ): Promise<PaginatedResponse<any>> {
    try {
      tracer.info('database', 'Getting institutional anomalies', { page, limit, filters });

      const queryParams = {
        page,
        limit,
        ...filters
      };

      const result = await this.fetchApi<PaginatedResponse<any>>('/anomalies/institutional', {}, queryParams);
      tracer.info('database', 'Institutional anomalies retrieved successfully', {
        count: result.data?.length || 0,
        total: result.total || 0
      });
      return result;
    } catch (error) {
      tracer.error('database', 'Failed to get institutional anomalies', { error, page, limit, filters });
      logger.error('api', 'Failed to get institutional anomalies', { error });
      throw error;
    }
  }

  public async getAnomaliesByBranch(): Promise<BranchAnomaly[]> {
    try {
      tracer.info('database', 'Getting anomalies by branch');

      // Try to get data from Supabase first
      try {
        const supabaseData = await supabaseService.getAnomaliesByBranch();
        return supabaseData;
      } catch (supabaseError) {
        tracer.warning('database', 'Failed to get anomalies by branch from Supabase, falling back to API', { error: supabaseError });

        // Fall back to API
        const data = await this.fetchApi<BranchAnomaly[]>('/anomalies/by-branch');
        tracer.info('database', 'Anomalies by branch retrieved successfully', { count: data?.length || 0 });
        return Array.isArray(data) ? data : [];
      }
    } catch (error) {
      tracer.error('database', 'Failed to get anomalies by branch', { error });
      logger.error('api', 'Failed to get anomalies by branch', { error });
      throw error;
    }
  }

  public async getGlobalTrackingData(startDate?: string, endDate?: string, clientTypes?: string[], agencyCode?: string): Promise<TrackingData[]> {
    try {
      tracer.info('database', 'Getting global tracking data', { startDate, endDate, clientTypes, agencyCode });

      // Check if we're running on Netlify (no backend)
      const isNetlify = window.location.hostname.includes('netlify.app');
      if (isNetlify || isDemoMode) {
        tracer.info('database', 'Using demo data for global tracking data (Netlify or demo mode)');
        return demoDataProvider.getGlobalTrackingData();
      }

      const params: Record<string, any> = {};

      if (startDate) {
        params.startDate = startDate;
      }

      // Try to get data from Supabase first
      try {
        const supabaseData = await supabaseService.getGlobalTrackingData(startDate || '', endDate || '', clientTypes || [], agencyCode);
        return supabaseData;
      } catch (supabaseError) {
        tracer.warning('database', 'Failed to get global tracking data from Supabase, falling back to API', { error: supabaseError });

        // Fall back to API
        const params: Record<string, any> = {
          startDate,
          endDate
        };

        if (clientTypes && clientTypes.length > 0 && clientTypes.length < 3) {
          params.clientTypes = clientTypes.join(',');
        }

        if (agencyCode) {
          params.agencyCode = agencyCode;
        }

        const result = await this.fetchApi<TrackingData[]>('/tracking/global', {}, params);
        tracer.info('database', 'Global tracking data retrieved successfully', { count: result?.length || 0 });
        return result;
      }
    } catch (error) {
      tracer.error('database', 'Failed to get global tracking data', { error, startDate, endDate, clientTypes, agencyCode });
      logger.error('api', 'Failed to get global tracking data', { error });
      throw error;
    }
  }

  public async executeQuery(query: string) {
    try {
      tracer.info('database', 'Executing custom query', { queryLength: query.length });

      // Try to execute query in Supabase first
      try {
        const supabaseResult = await supabaseService.executeQuery(query);
        return supabaseResult;
      } catch (supabaseError) {
        tracer.warning('database', 'Failed to execute query in Supabase, falling back to API', { error: supabaseError });

        // Fall back to API
        const result = await this.fetchApi('/query/execute', {
          method: 'POST',
          body: JSON.stringify({ query })
        }, {}, false, false);
        tracer.info('database', 'Query executed successfully', { resultSize: JSON.stringify(result).length });
        return result;
      }
    } catch (error) {
      tracer.error('database', 'Query execution failed', { error, queryLength: query.length });
      logger.error('api', 'Query execution failed', { error });
      throw error;
    }
  }

  public async clearCache(): Promise<void> {
    try {
      tracer.info('database', 'Clearing cache');

      // Clear Supabase cache
      try {
        await supabaseService.clearCache();
      } catch (supabaseError) {
        tracer.warning('database', 'Failed to clear Supabase cache', { error: supabaseError });
      }

      // Clear API cache
      try {
        await this.fetchApi('/cache/clear', { method: 'POST' }, {}, false, false);
      } catch (apiError) {
        tracer.warning('database', 'Failed to clear API cache', { error: apiError });
      }

      this.cache.clear();
      this.loadingPromises.clear();
      this.retryCount.clear();
      tracer.info('database', 'Cache cleared successfully');
      logger.info('system', 'Cache cleared successfully');
    } catch (error) {
      tracer.error('database', 'Failed to clear cache', { error });
      logger.error('api', 'Failed to clear cache', { error });
    }
  }

  public async prefetchCommonData(): Promise<void> {
    try {
      tracer.info('database', 'Starting data prefetch');

      // Prefetch in parallel with error handling and shorter timeouts
      const prefetchPromises = [
        this.fetchApi<ClientStats>('/stats/clients', {}, {}, true)
            .catch(e => {
              tracer.error('database', 'Prefetch client stats failed', { error: e });
              logger.error('api', 'Prefetch client stats failed', { error: e });
              return null;
            }),
        this.fetchApi<BranchAnomaly[]>('/anomalies/by-branch', {}, {}, true)
            .catch(e => {
              tracer.error('database', 'Prefetch branch anomalies failed', { error: e });
              logger.error('api', 'Prefetch branch anomalies failed', { error: e });
              return null;
            }),
        this.fetchApi<ValidationMetric[]>('/stats/validation-metrics', {}, {}, true)
            .catch(e => {
              tracer.error('database', 'Prefetch validation metrics failed', { error: e });
              logger.error('api', 'Prefetch validation metrics failed', { error: e });
              return null;
            }),
        this.fetchApi<PaginatedResponse<any>>('/anomalies/individual', {}, { page: 1, limit: 10 }, true)
            .catch(e => {
              tracer.error('database', 'Prefetch individual anomalies failed', { error: e });
              logger.error('api', 'Prefetch individual anomalies failed', { error: e });
              return null;
            }),
        this.fetchApi<PaginatedResponse<any>>('/anomalies/corporate', {}, { page: 1, limit: 10 }, true)
            .catch(e => {
              tracer.error('database', 'Prefetch corporate anomalies failed', { error: e });
              logger.error('api', 'Prefetch corporate anomalies failed', { error: e });
              return null;
            }),
        this.fetchApi<FatcaStats>('/fatca/stats', {}, { clientType: 'all' }, true)
            .catch(e => {
              tracer.error('database', 'Prefetch FATCA stats failed', { error: e });
              logger.error('api', 'Prefetch FATCA stats failed', { error: e });
              return null;
            }),
        this.fetchApi<PaginatedResponse<any>>('/fatca/clients', {}, { page: 1, limit: 10, clientType: '1' }, true)
            .catch(e => {
              tracer.error('database', 'Prefetch FATCA clients failed', { error: e });
              logger.error('api', 'Prefetch FATCA clients failed', { error: e });
              return null;
            }),
        this.fetchApi<PaginatedResponse<any>>('/fatca/corporate', {}, { page: 1, limit: 10 }, true)
            .catch(e => {
              tracer.error('database', 'Prefetch corporate FATCA clients failed', { error: e });
              logger.error('api', 'Prefetch corporate FATCA clients failed', { error: e });
              return null;
            }),
        this.fetchApi<FatcaIndicators>('/fatca/indicators', {}, {}, true)
            .catch(e => {
              tracer.error('database', 'Prefetch FATCA indicators failed', { error: e });
              logger.error('api', 'Prefetch FATCA indicators failed', { error: e });
              return null;
            })
      ];

      // Use Promise.allSettled to handle all promises regardless of success/failure
      const results = await Promise.allSettled(prefetchPromises);

      // Log prefetch results
      const successCount = results.filter(r => r.status === 'fulfilled' && r.value !== null).length;
      const failureCount = results.filter(r => r.status === 'rejected' || r.value === null).length;

      tracer.info('database', 'Data prefetch completed', {
        total: results.length,
        success: successCount,
        failure: failureCount
      });

      logger.info('system', 'Data prefetch completed');
    } catch (error) {
      tracer.error('database', 'Failed to prefetch common data', { error });
      logger.error('api', 'Failed to prefetch common data', { error });
    }
  }

  // Performance monitoring
  public getCacheStats() {
    const stats = {
      cacheSize: this.cache.size,
      activeRequests: this.activeRequests.size,
      queuedRequests: this.requestQueue.size,
      abortControllers: this.abortControllers.size,
      loadingPromises: this.loadingPromises.size
    };

    tracer.debug('database', 'Cache stats retrieved', stats);

    return stats;
  }
}

export const db = DatabaseService.getInstance();