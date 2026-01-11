import { apiService } from './apiService';

export interface InformixClient {
  client_id: string;
  name: string;
  firstname: string;
  gender?: string;
  birth_date?: string;
  birth_city?: string;
  birth_department?: string;
  birth_country?: string;
  client_type: string;
  nationality?: string;
  residence_country?: string;
  agency_code?: string;
  manager_code?: string;
  address?: string;
  city?: string;
  department?: string;
  country?: string;
  postal_code?: string;
  phone?: string;
  fax?: string;
  email?: string;
  id_type?: string;
  id_number?: string;
  id_issue_date?: string;
  id_issue_place?: string;
  id_issuing_authority?: string;
  id_expiry_date?: string;
  mother_name?: string;
  company_name?: string;
  trade_name?: string;
  legal_form?: string;
  trade_register_number?: string;
  trade_register_date?: string;
  trade_register_place?: string;
  activity_code?: string;
  creation_date?: string;
  employee_count?: number;
  share_capital?: number;
  vat_number?: string;
  status?: string;
  fatca_status?: string;
  fatca_date?: string;
  pep_indicator?: string;
  freeze_indicator?: string;
  opening_date?: string;
  last_modified_date?: string;
}

export interface InformixAnomaly {
  client_id: string;
  name: string;
  firstname?: string;
  client_type: string;
  agency_code?: string;
  nationality?: string;
  id_number?: string;
  id_type?: string;
  id_expiry_date?: string;
  phone?: string;
  email?: string;
  address?: string;
  birth_date?: string;
  company_name?: string;
  trade_register_number?: string;
  anomaly_type: string;
  severity?: string;
}

export interface InformixFatcaClient {
  client_id: string;
  name: string;
  firstname?: string;
  client_type: string;
  nationality: string;
  residence_country?: string;
  birth_country?: string;
  fatca_status: string;
  fatca_date?: string;
  agency_code?: string;
  id_number?: string;
  id_type?: string;
  company_name?: string;
  pep_indicator?: string;
  us_indicator_type?: string;
}

export interface InformixPepClient {
  client_id: string;
  name: string;
  firstname?: string;
  client_type: string;
  nationality?: string;
  agency_code?: string;
  pep_indicator: string;
  status?: string;
  company_name?: string;
}

export interface InformixExpiredDocument {
  client_id: string;
  name: string;
  firstname?: string;
  client_type: string;
  agency_code?: string;
  id_type: string;
  id_number: string;
  id_issue_date?: string;
  id_expiry_date: string;
  id_issue_place?: string;
  days_expired: number;
}

export interface InformixDuplicate {
  client_id_1: string;
  client_id_2: string;
  name_1: string;
  name_2: string;
  firstname_1?: string;
  firstname_2?: string;
  birth_date_1?: string;
  birth_date_2?: string;
  id_number_1?: string;
  id_number_2?: string;
  mother_name_1?: string;
  mother_name_2?: string;
  agency_1?: string;
  agency_2?: string;
  duplicate_reason: string;
}

export interface InformixConnectionStatus {
  connected: boolean;
  message: string;
  timestamp: string;
  totalClients?: number;
}

export interface InformixAnomalyResult {
  anomalies: InformixAnomaly[];
  total: number;
  source: string;
  timestamp: string;
  byAnomalyType: Record<string, number>;
  bySeverity?: Record<string, number>;
  statistics?: {
    nomManquant: number;
    prenomManquant: number;
    adresseManquante: number;
    telephoneManquant: number;
    emailManquant: number;
    pieceIdentiteManquante: number;
    pieceIdentiteExpiree: number;
    dateNaissanceManquante: number;
    raisonSocialeManquante: number;
    registreCommerceManquant: number;
  };
}

export interface InformixFatcaResult {
  clients: InformixFatcaClient[];
  total: number;
  status: string;
  source: string;
  timestamp: string;
  byNationality: Record<string, number>;
  byResidence?: Record<string, number>;
}

export interface InformixFatcaStats {
  pending: number;
  compliant: number;
  nonCompliant: number;
  reviewRequired: number;
  total: number;
  complianceRate: number;
  source: string;
  timestamp: string;
}

export interface InformixClientStats {
  totalClients: number;
  byClientType: Record<string, number>;
  source: string;
  timestamp: string;
}

export interface InformixGlobalStats {
  total_clients: number;
  particuliers: number;
  societes: number;
  entreprises_individuelles: number;
  fatca_pending: number;
  fatca_compliant: number;
  fatca_non_compliant: number;
  fatca_review: number;
  pep_count: number;
  expired_documents: number;
  us_persons: number;
  missing_names: number;
  missing_id_numbers: number;
  missing_addresses: number;
  source: string;
  timestamp: string;
}

export interface InformixAgencyStats {
  agency_code: string;
  total_clients: number;
  particuliers: number;
  societes: number;
  entreprises_individuelles: number;
  fatca_pending: number;
  fatca_compliant: number;
  fatca_non_compliant: number;
  pep_count: number;
  expired_documents: number;
  source: string;
  timestamp: string;
}

export interface InformixAnomalyByAgency {
  agency_code: string;
  total_anomalies: number;
  nom_manquant: number;
  id_manquant: number;
  id_expire: number;
  adresse_manquante: number;
  telephone_manquant: number;
}

class InformixService {
  private baseUrl = '/api/informix';

  async testConnection(): Promise<InformixConnectionStatus> {
    try {
      const response = await apiService.get<{ data: InformixConnectionStatus }>(
        `${this.baseUrl}/test-connection`
      );
      return response.data;
    } catch (error) {
      console.error('Error testing Informix connection:', error);
      return {
        connected: false,
        message: 'Erreur de connexion au service',
        timestamp: new Date().toISOString(),
      };
    }
  }

  async getClient(clientId: string): Promise<InformixClient | null> {
    try {
      const response = await apiService.get<{ data: InformixClient }>(
        `${this.baseUrl}/clients/${clientId}`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching client from Informix:', error);
      return null;
    }
  }

  async searchClients(term: string, limit: number = 100): Promise<{ clients: InformixClient[]; total: number }> {
    try {
      const response = await apiService.get<{ data: { clients: InformixClient[]; total: number } }>(
        `${this.baseUrl}/clients/search?term=${encodeURIComponent(term)}&limit=${limit}`
      );
      return response.data || { clients: [], total: 0 };
    } catch (error) {
      console.error('Error searching clients in Informix:', error);
      return { clients: [], total: 0 };
    }
  }

  async getClientStatistics(): Promise<InformixClientStats | null> {
    try {
      const response = await apiService.get<{ data: InformixClientStats }>(
        `${this.baseUrl}/clients/statistics`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching client statistics from Informix:', error);
      return null;
    }
  }

  async getGlobalStatistics(): Promise<InformixGlobalStats | null> {
    try {
      const response = await apiService.get<{ data: InformixGlobalStats }>(
        `${this.baseUrl}/statistics/global`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching global statistics from Informix:', error);
      return null;
    }
  }

  async getAnomalies(
    limit: number = 1000,
    agencyCode?: string,
    clientType?: string
  ): Promise<InformixAnomalyResult | null> {
    try {
      const params = new URLSearchParams({ limit: limit.toString() });
      if (agencyCode) params.append('agencyCode', agencyCode);
      if (clientType) params.append('clientType', clientType);

      const response = await apiService.get<{ data: InformixAnomalyResult }>(
        `${this.baseUrl}/anomalies?${params.toString()}`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching anomalies from Informix:', error);
      return null;
    }
  }

  async getAnomalyStatisticsByAgency(): Promise<{ agencyStats: InformixAnomalyByAgency[]; totalAgencies: number } | null> {
    try {
      const response = await apiService.get<{ data: { agencyStats: InformixAnomalyByAgency[]; totalAgencies: number } }>(
        `${this.baseUrl}/anomalies/by-agency`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching anomaly statistics by agency from Informix:', error);
      return null;
    }
  }

  async detectAnomalies(batchSize: number = 5000): Promise<InformixAnomalyResult | null> {
    try {
      const response = await apiService.get<{ data: InformixAnomalyResult }>(
        `${this.baseUrl}/anomalies/detect?batchSize=${batchSize}`
      );
      return response.data;
    } catch (error) {
      console.error('Error detecting anomalies from Informix:', error);
      return null;
    }
  }

  async getFatcaClients(
    limit: number = 1000,
    status?: string,
    clientType?: string
  ): Promise<InformixFatcaResult | null> {
    try {
      const params = new URLSearchParams({ limit: limit.toString() });
      if (status) params.append('status', status);
      if (clientType) params.append('clientType', clientType);

      const response = await apiService.get<{ data: InformixFatcaResult }>(
        `${this.baseUrl}/fatca?${params.toString()}`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching FATCA clients from Informix:', error);
      return null;
    }
  }

  async getFatcaStatistics(): Promise<InformixFatcaStats | null> {
    try {
      const response = await apiService.get<{ data: InformixFatcaStats }>(
        `${this.baseUrl}/fatca/statistics`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching FATCA statistics from Informix:', error);
      return null;
    }
  }

  async getUsPersons(limit: number = 500): Promise<{ usPersons: InformixFatcaClient[]; total: number; byIndicatorType: Record<string, number> } | null> {
    try {
      const response = await apiService.get<{ data: { usPersons: InformixFatcaClient[]; total: number; byIndicatorType: Record<string, number> } }>(
        `${this.baseUrl}/fatca/us-persons?limit=${limit}`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching US Persons from Informix:', error);
      return null;
    }
  }

  async getPepClients(limit: number = 500): Promise<{ pepClients: InformixPepClient[]; total: number } | null> {
    try {
      const response = await apiService.get<{ data: { pepClients: InformixPepClient[]; total: number } }>(
        `${this.baseUrl}/pep?limit=${limit}`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching PEP clients from Informix:', error);
      return null;
    }
  }

  async getExpiredDocuments(limit: number = 500): Promise<{ expiredDocuments: InformixExpiredDocument[]; total: number; byIdType: Record<string, number> } | null> {
    try {
      const response = await apiService.get<{ data: { expiredDocuments: InformixExpiredDocument[]; total: number; byIdType: Record<string, number> } }>(
        `${this.baseUrl}/expired-documents?limit=${limit}`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching expired documents from Informix:', error);
      return null;
    }
  }

  async getPotentialDuplicates(limit: number = 500): Promise<{ duplicates: InformixDuplicate[]; total: number; byReason: Record<string, number> } | null> {
    try {
      const response = await apiService.get<{ data: { duplicates: InformixDuplicate[]; total: number; byReason: Record<string, number> } }>(
        `${this.baseUrl}/duplicates?limit=${limit}`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching potential duplicates from Informix:', error);
      return null;
    }
  }

  async getClientsByAgency(agencyCode: string, limit: number = 1000): Promise<{ clients: InformixClient[]; total: number } | null> {
    try {
      const response = await apiService.get<{ data: { clients: InformixClient[]; total: number } }>(
        `${this.baseUrl}/agency/${agencyCode}/clients?limit=${limit}`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching clients by agency from Informix:', error);
      return null;
    }
  }

  async getAgencyStatistics(agencyCode: string): Promise<InformixAgencyStats | null> {
    try {
      const response = await apiService.get<{ data: InformixAgencyStats }>(
        `${this.baseUrl}/agency/${agencyCode}/statistics`
      );
      return response.data;
    } catch (error) {
      console.error('Error fetching agency statistics from Informix:', error);
      return null;
    }
  }

  async syncAnomalies(batchSize: number = 5000): Promise<{ success: boolean; message: string; fetched?: number }> {
    try {
      const response = await apiService.post<{ message: string; data: { fetched: number } }>(
        `${this.baseUrl}/sync-anomalies?batchSize=${batchSize}`,
        {}
      );
      return { success: true, message: response.message || 'Synchronisation reussie', fetched: response.data?.fetched };
    } catch (error) {
      console.error('Error syncing anomalies from Informix:', error);
      return { success: false, message: 'Erreur de synchronisation' };
    }
  }

  async syncFatca(batchSize: number = 5000): Promise<{ success: boolean; message: string; fetched?: number }> {
    try {
      const response = await apiService.post<{ message: string; data: { fetched: number } }>(
        `${this.baseUrl}/sync-fatca?batchSize=${batchSize}`,
        {}
      );
      return { success: true, message: response.message || 'Synchronisation FATCA reussie', fetched: response.data?.fetched };
    } catch (error) {
      console.error('Error syncing FATCA from Informix:', error);
      return { success: false, message: 'Erreur de synchronisation FATCA' };
    }
  }

  isEnabled(): boolean {
    return true;
  }
}

export const informixService = new InformixService();
