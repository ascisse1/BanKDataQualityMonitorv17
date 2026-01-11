import { tracer } from './tracer';
import { logger } from './logger';

/**
 * Service pour appeler le backend Java (port 8080) qui se connecte à Informix
 */
class BackendApiService {
  private static instance: BackendApiService;
  private baseUrl: string;

  private constructor() {
    this.baseUrl = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8080';
    tracer.info('api', 'Service API Backend initialisé', { baseUrl: this.baseUrl });
  }

  public static getInstance(): BackendApiService {
    if (!BackendApiService.instance) {
      BackendApiService.instance = new BackendApiService();
    }
    return BackendApiService.instance;
  }

  private getHeaders(): HeadersInit {
    const token = localStorage.getItem('auth_token');
    const headers: HeadersInit = {
      'Content-Type': 'application/json'
    };

    if (token) {
      headers['Authorization'] = `Bearer ${token}`;
    }

    return headers;
  }

  public async get<T>(endpoint: string, params?: Record<string, any>): Promise<T> {
    try {
      const url = new URL(`${this.baseUrl}${endpoint}`);
      if (params) {
        Object.keys(params).forEach(key => {
          if (params[key] !== undefined && params[key] !== null) {
            url.searchParams.append(key, params[key].toString());
          }
        });
      }

      tracer.info('api', `GET ${endpoint}`, { params });

      const response = await fetch(url.toString(), {
        method: 'GET',
        headers: this.getHeaders()
      });

      if (!response.ok) {
        throw new Error(`Erreur HTTP ${response.status}: ${response.statusText}`);
      }

      const data = await response.json();

      // Le backend renvoie { success: true, data: ... } ou juste les données
      if (data.success !== undefined && data.data !== undefined) {
        return data.data as T;
      }

      return data as T;
    } catch (error) {
      tracer.error('api', `Échec GET ${endpoint}`, { error, params });
      logger.error('api', `Échec de la requête GET ${endpoint}`, { error });
      throw error;
    }
  }

  public async post<T>(endpoint: string, body?: any): Promise<T> {
    try {
      tracer.info('api', `POST ${endpoint}`, { body });

      const response = await fetch(`${this.baseUrl}${endpoint}`, {
        method: 'POST',
        headers: this.getHeaders(),
        body: body ? JSON.stringify(body) : undefined
      });

      if (!response.ok) {
        throw new Error(`Erreur HTTP ${response.status}: ${response.statusText}`);
      }

      const data = await response.json();

      if (data.success !== undefined && data.data !== undefined) {
        return data.data as T;
      }

      return data as T;
    } catch (error) {
      tracer.error('api', `Échec POST ${endpoint}`, { error, body });
      logger.error('api', `Échec de la requête POST ${endpoint}`, { error });
      throw error;
    }
  }

  public async put<T>(endpoint: string, body?: any): Promise<T> {
    try {
      tracer.info('api', `PUT ${endpoint}`, { body });

      const response = await fetch(`${this.baseUrl}${endpoint}`, {
        method: 'PUT',
        headers: this.getHeaders(),
        body: body ? JSON.stringify(body) : undefined
      });

      if (!response.ok) {
        throw new Error(`Erreur HTTP ${response.status}: ${response.statusText}`);
      }

      const data = await response.json();

      if (data.success !== undefined && data.data !== undefined) {
        return data.data as T;
      }

      return data as T;
    } catch (error) {
      tracer.error('api', `Échec PUT ${endpoint}`, { error, body });
      logger.error('api', `Échec de la requête PUT ${endpoint}`, { error });
      throw error;
    }
  }

  public async delete<T>(endpoint: string): Promise<T> {
    try {
      tracer.info('api', `DELETE ${endpoint}`);

      const response = await fetch(`${this.baseUrl}${endpoint}`, {
        method: 'DELETE',
        headers: this.getHeaders()
      });

      if (!response.ok) {
        throw new Error(`Erreur HTTP ${response.status}: ${response.statusText}`);
      }

      const data = await response.json();

      if (data.success !== undefined && data.data !== undefined) {
        return data.data as T;
      }

      return data as T;
    } catch (error) {
      tracer.error('api', `Échec DELETE ${endpoint}`, { error });
      logger.error('api', `Échec de la requête DELETE ${endpoint}`, { error });
      throw error;
    }
  }
}

export const backendApi = BackendApiService.getInstance();
