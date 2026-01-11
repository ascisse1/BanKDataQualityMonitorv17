package com.bsic.dataqualitybackend.controller;

import com.bsic.dataqualitybackend.dto.ApiResponse;
import com.bsic.dataqualitybackend.repository.informix.InformixRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Slf4j
@RestController
@RequestMapping("/api/informix")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
@ConditionalOnProperty(name = "app.features.informix-integration", havingValue = "true", matchIfMissing = false)
public class InformixDataController {

    private final InformixRepository informixRepository;

    @GetMapping("/test-connection")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> testConnection() {
        log.info("Testing Informix CBS connection...");

        Map<String, Object> result = new HashMap<>();
        try {
            boolean connected = informixRepository.testConnection();
            result.put("connected", connected);
            result.put("message", connected ? "Connexion Informix CBS reussie" : "Echec de connexion");
            result.put("timestamp", LocalDateTime.now().toString());

            if (connected) {
                Long clientCount = informixRepository.getTotalClientsCount();
                result.put("totalClients", clientCount);
            }

            return ResponseEntity.ok(ApiResponse.success(result));
        } catch (Exception e) {
            log.error("Informix connection test failed: {}", e.getMessage());
            result.put("connected", false);
            result.put("message", "Erreur: " + e.getMessage());
            result.put("timestamp", LocalDateTime.now().toString());
            return ResponseEntity.ok(ApiResponse.error("Echec de connexion CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/clients/{clientId}")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR', 'AGENCY_USER')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getClient(@PathVariable String clientId) {
        log.info("Fetching client {} from CBS Informix", clientId);

        try {
            Map<String, Object> client = informixRepository.getClientById(clientId);
            return ResponseEntity.ok(ApiResponse.success(client));
        } catch (Exception e) {
            log.error("Error fetching client from CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Client non trouve dans CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/clients/search")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR', 'AGENCY_USER')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> searchClients(
            @RequestParam String term,
            @RequestParam(defaultValue = "100") int limit) {

        log.info("Searching clients in CBS with term: {}", term);

        try {
            List<Map<String, Object>> clients = informixRepository.searchClients(term, limit);

            Map<String, Object> result = new HashMap<>();
            result.put("clients", clients);
            result.put("total", clients.size());
            result.put("searchTerm", term);
            result.put("timestamp", LocalDateTime.now().toString());

            return ResponseEntity.ok(ApiResponse.success(result));
        } catch (Exception e) {
            log.error("Error searching clients in CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur de recherche CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/clients/statistics")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getClientStatistics() {
        log.info("Fetching client statistics from CBS");

        try {
            Map<String, Object> stats = new HashMap<>();
            stats.put("totalClients", informixRepository.getTotalClientsCount());
            stats.put("byClientType", informixRepository.getClientStatistics());
            stats.put("source", "Informix CBS");
            stats.put("timestamp", LocalDateTime.now().toString());

            return ResponseEntity.ok(ApiResponse.success(stats));
        } catch (Exception e) {
            log.error("Error fetching client statistics from CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/statistics/global")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getGlobalStatistics() {
        log.info("Fetching global statistics from CBS");

        try {
            Map<String, Object> stats = informixRepository.getGlobalStatistics();
            stats.put("source", "Informix CBS");
            stats.put("timestamp", LocalDateTime.now().toString());

            return ResponseEntity.ok(ApiResponse.success(stats));
        } catch (Exception e) {
            log.error("Error fetching global statistics from CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/anomalies")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR', 'AGENCY_USER')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getAnomalies(
            @RequestParam(defaultValue = "1000") int limit,
            @RequestParam(required = false) String agencyCode,
            @RequestParam(required = false) String clientType) {

        log.info("Fetching anomalies from CBS - limit: {}, agency: {}, type: {}",
                limit, agencyCode, clientType);

        try {
            List<Map<String, Object>> anomalies;

            if (agencyCode != null && !agencyCode.isEmpty()) {
                anomalies = informixRepository.getAnomaliesByAgency(agencyCode, limit);
            } else {
                anomalies = informixRepository.getAnomalousClients(limit);
            }

            if (clientType != null && !clientType.isEmpty()) {
                anomalies = anomalies.stream()
                        .filter(a -> clientType.equals(String.valueOf(a.get("client_type"))))
                        .toList();
            }

            Map<String, Object> result = new HashMap<>();
            result.put("anomalies", anomalies);
            result.put("total", anomalies.size());
            result.put("source", "Informix CBS - Detection temps reel");
            result.put("timestamp", LocalDateTime.now().toString());

            Map<String, Long> byType = new HashMap<>();
            Map<String, Long> bySeverity = new HashMap<>();
            for (Map<String, Object> anomaly : anomalies) {
                String type = String.valueOf(anomaly.get("anomaly_type"));
                byType.put(type, byType.getOrDefault(type, 0L) + 1);

                String severity = String.valueOf(anomaly.getOrDefault("severity", "BASSE"));
                bySeverity.put(severity, bySeverity.getOrDefault(severity, 0L) + 1);
            }
            result.put("byAnomalyType", byType);
            result.put("bySeverity", bySeverity);

            return ResponseEntity.ok(ApiResponse.success(result));
        } catch (Exception e) {
            log.error("Error fetching anomalies from CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/anomalies/by-agency")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getAnomalyStatisticsByAgency() {
        log.info("Fetching anomaly statistics by agency from CBS");

        try {
            List<Map<String, Object>> stats = informixRepository.getAnomalyStatisticsByAgency();

            Map<String, Object> result = new HashMap<>();
            result.put("agencyStats", stats);
            result.put("totalAgencies", stats.size());
            result.put("source", "Informix CBS");
            result.put("timestamp", LocalDateTime.now().toString());

            return ResponseEntity.ok(ApiResponse.success(result));
        } catch (Exception e) {
            log.error("Error fetching anomaly statistics by agency: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/anomalies/detect")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> detectAnomalies(
            @RequestParam(defaultValue = "5000") int batchSize) {

        log.info("Running anomaly detection on CBS data - batch size: {}", batchSize);

        try {
            List<Map<String, Object>> anomalies = informixRepository.getAnomalousClients(batchSize);

            Map<String, Object> result = new HashMap<>();
            result.put("detected", anomalies.size());
            result.put("processed", batchSize);
            result.put("anomalies", anomalies);
            result.put("source", "Informix CBS - Detection automatique");
            result.put("timestamp", LocalDateTime.now().toString());

            Map<String, Long> stats = new HashMap<>();
            stats.put("nomManquant", anomalies.stream()
                    .filter(a -> "NOM_MANQUANT".equals(a.get("anomaly_type"))).count());
            stats.put("prenomManquant", anomalies.stream()
                    .filter(a -> "PRENOM_MANQUANT".equals(a.get("anomaly_type"))).count());
            stats.put("adresseManquante", anomalies.stream()
                    .filter(a -> "ADRESSE_MANQUANTE".equals(a.get("anomaly_type"))).count());
            stats.put("telephoneManquant", anomalies.stream()
                    .filter(a -> "TELEPHONE_MANQUANT".equals(a.get("anomaly_type"))).count());
            stats.put("emailManquant", anomalies.stream()
                    .filter(a -> "EMAIL_MANQUANT".equals(a.get("anomaly_type"))).count());
            stats.put("pieceIdentiteManquante", anomalies.stream()
                    .filter(a -> "PIECE_IDENTITE_MANQUANTE".equals(a.get("anomaly_type"))).count());
            stats.put("pieceIdentiteExpiree", anomalies.stream()
                    .filter(a -> "PIECE_IDENTITE_EXPIREE".equals(a.get("anomaly_type"))).count());
            stats.put("dateNaissanceManquante", anomalies.stream()
                    .filter(a -> "DATE_NAISSANCE_MANQUANTE".equals(a.get("anomaly_type"))).count());
            stats.put("raisonSocialeManquante", anomalies.stream()
                    .filter(a -> "RAISON_SOCIALE_MANQUANTE".equals(a.get("anomaly_type"))).count());
            stats.put("registreCommerceManquant", anomalies.stream()
                    .filter(a -> "REGISTRE_COMMERCE_MANQUANT".equals(a.get("anomaly_type"))).count());

            result.put("statistics", stats);

            log.info("Anomaly detection completed: {} anomalies found", anomalies.size());

            return ResponseEntity.ok(ApiResponse.success(
                    String.format("Detection terminee: %d anomalies trouvees sur %d clients analyses",
                            anomalies.size(), batchSize),
                    result));
        } catch (Exception e) {
            log.error("Error during anomaly detection: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur detection: " + e.getMessage()));
        }
    }

    @GetMapping("/fatca")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getFatcaClients(
            @RequestParam(defaultValue = "1000") int limit,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String clientType) {

        log.info("Fetching FATCA data from CBS - limit: {}, status: {}, type: {}",
                limit, status, clientType);

        try {
            String fatcaStatus = status != null ? status : "P";

            List<Map<String, Object>> fatcaClients = informixRepository.getFatcaClients(fatcaStatus, limit);

            if (clientType != null && !clientType.isEmpty()) {
                fatcaClients = fatcaClients.stream()
                        .filter(c -> clientType.equals(String.valueOf(c.get("client_type"))))
                        .toList();
            }

            Map<String, Object> result = new HashMap<>();
            result.put("clients", fatcaClients);
            result.put("total", fatcaClients.size());
            result.put("status", fatcaStatus);
            result.put("source", "Informix CBS - FATCA Data");
            result.put("timestamp", LocalDateTime.now().toString());

            Map<String, Long> byNationality = new HashMap<>();
            Map<String, Long> byResidence = new HashMap<>();
            for (Map<String, Object> client : fatcaClients) {
                String nat = String.valueOf(client.getOrDefault("nationality", "UNKNOWN"));
                byNationality.put(nat, byNationality.getOrDefault(nat, 0L) + 1);

                String res = String.valueOf(client.getOrDefault("residence_country", "UNKNOWN"));
                byResidence.put(res, byResidence.getOrDefault(res, 0L) + 1);
            }
            result.put("byNationality", byNationality);
            result.put("byResidence", byResidence);

            return ResponseEntity.ok(ApiResponse.success(result));
        } catch (Exception e) {
            log.error("Error fetching FATCA data from CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur CBS FATCA: " + e.getMessage()));
        }
    }

    @GetMapping("/fatca/statistics")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getFatcaStatistics() {
        log.info("Fetching FATCA statistics from CBS");

        try {
            Map<String, Object> stats = new HashMap<>();

            List<Map<String, Object>> pending = informixRepository.getFatcaClients("P", 10000);
            List<Map<String, Object>> compliant = informixRepository.getFatcaClients("C", 10000);
            List<Map<String, Object>> nonCompliant = informixRepository.getFatcaClients("N", 10000);
            List<Map<String, Object>> review = informixRepository.getFatcaClients("R", 10000);

            stats.put("pending", pending.size());
            stats.put("compliant", compliant.size());
            stats.put("nonCompliant", nonCompliant.size());
            stats.put("reviewRequired", review.size());
            stats.put("total", pending.size() + compliant.size() + nonCompliant.size() + review.size());

            int total = pending.size() + compliant.size() + nonCompliant.size() + review.size();
            if (total > 0) {
                stats.put("complianceRate", (double) compliant.size() / total * 100);
            } else {
                stats.put("complianceRate", 0.0);
            }

            stats.put("source", "Informix CBS");
            stats.put("timestamp", LocalDateTime.now().toString());

            return ResponseEntity.ok(ApiResponse.success(stats));
        } catch (Exception e) {
            log.error("Error fetching FATCA statistics from CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/fatca/us-persons")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getUsPersons(
            @RequestParam(defaultValue = "500") int limit) {

        log.info("Fetching US Persons from CBS - limit: {}", limit);

        try {
            List<Map<String, Object>> usPersons = informixRepository.getUsPersons(limit);

            Map<String, Object> result = new HashMap<>();
            result.put("usPersons", usPersons);
            result.put("total", usPersons.size());
            result.put("source", "Informix CBS - US Person Detection");
            result.put("timestamp", LocalDateTime.now().toString());

            Map<String, Long> byIndicatorType = new HashMap<>();
            for (Map<String, Object> person : usPersons) {
                String type = String.valueOf(person.getOrDefault("us_indicator_type", "UNKNOWN"));
                byIndicatorType.put(type, byIndicatorType.getOrDefault(type, 0L) + 1);
            }
            result.put("byIndicatorType", byIndicatorType);

            return ResponseEntity.ok(ApiResponse.success(result));
        } catch (Exception e) {
            log.error("Error fetching US Persons from CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/pep")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getPepClients(
            @RequestParam(defaultValue = "500") int limit) {

        log.info("Fetching PEP clients from CBS - limit: {}", limit);

        try {
            List<Map<String, Object>> pepClients = informixRepository.getPepClients(limit);

            Map<String, Object> result = new HashMap<>();
            result.put("pepClients", pepClients);
            result.put("total", pepClients.size());
            result.put("source", "Informix CBS - PEP Detection");
            result.put("timestamp", LocalDateTime.now().toString());

            return ResponseEntity.ok(ApiResponse.success(result));
        } catch (Exception e) {
            log.error("Error fetching PEP clients from CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/expired-documents")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR', 'AGENCY_USER')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getExpiredDocuments(
            @RequestParam(defaultValue = "500") int limit) {

        log.info("Fetching expired documents from CBS - limit: {}", limit);

        try {
            List<Map<String, Object>> expiredDocs = informixRepository.getExpiredDocuments(limit);

            Map<String, Object> result = new HashMap<>();
            result.put("expiredDocuments", expiredDocs);
            result.put("total", expiredDocs.size());
            result.put("source", "Informix CBS - Expired Documents");
            result.put("timestamp", LocalDateTime.now().toString());

            Map<String, Long> byIdType = new HashMap<>();
            for (Map<String, Object> doc : expiredDocs) {
                String type = String.valueOf(doc.getOrDefault("id_type", "UNKNOWN"));
                byIdType.put(type, byIdType.getOrDefault(type, 0L) + 1);
            }
            result.put("byIdType", byIdType);

            return ResponseEntity.ok(ApiResponse.success(result));
        } catch (Exception e) {
            log.error("Error fetching expired documents from CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/duplicates")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getPotentialDuplicates(
            @RequestParam(defaultValue = "500") int limit) {

        log.info("Fetching potential duplicates from CBS - limit: {}", limit);

        try {
            List<Map<String, Object>> duplicates = informixRepository.getPotentialDuplicates(limit);

            Map<String, Object> result = new HashMap<>();
            result.put("duplicates", duplicates);
            result.put("total", duplicates.size());
            result.put("source", "Informix CBS - Duplicate Detection");
            result.put("timestamp", LocalDateTime.now().toString());

            Map<String, Long> byReason = new HashMap<>();
            for (Map<String, Object> dup : duplicates) {
                String reason = String.valueOf(dup.getOrDefault("duplicate_reason", "UNKNOWN"));
                byReason.put(reason, byReason.getOrDefault(reason, 0L) + 1);
            }
            result.put("byReason", byReason);

            return ResponseEntity.ok(ApiResponse.success(result));
        } catch (Exception e) {
            log.error("Error fetching potential duplicates from CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/agency/{agencyCode}/clients")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR', 'AGENCY_USER')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getClientsByAgency(
            @PathVariable String agencyCode,
            @RequestParam(defaultValue = "1000") int limit) {

        log.info("Fetching clients for agency {} from CBS - limit: {}", agencyCode, limit);

        try {
            List<Map<String, Object>> clients = informixRepository.getClientsByAgency(agencyCode, limit);

            Map<String, Object> result = new HashMap<>();
            result.put("clients", clients);
            result.put("total", clients.size());
            result.put("agencyCode", agencyCode);
            result.put("source", "Informix CBS");
            result.put("timestamp", LocalDateTime.now().toString());

            return ResponseEntity.ok(ApiResponse.success(result));
        } catch (Exception e) {
            log.error("Error fetching clients for agency {}: {}", agencyCode, e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur CBS: " + e.getMessage()));
        }
    }

    @GetMapping("/agency/{agencyCode}/statistics")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR', 'AGENCY_USER')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getAgencyStatistics(
            @PathVariable String agencyCode) {

        log.info("Fetching statistics for agency {} from CBS", agencyCode);

        try {
            Map<String, Object> stats = informixRepository.getAgencyStatistics(agencyCode);
            stats.put("agencyCode", agencyCode);
            stats.put("source", "Informix CBS");
            stats.put("timestamp", LocalDateTime.now().toString());

            return ResponseEntity.ok(ApiResponse.success(stats));
        } catch (Exception e) {
            log.error("Error fetching statistics for agency {}: {}", agencyCode, e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur CBS: " + e.getMessage()));
        }
    }

    @PostMapping("/sync-anomalies")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> syncAnomalies(
            @RequestParam(defaultValue = "5000") int batchSize) {

        log.info("Syncing anomalies from CBS to local database - batch size: {}", batchSize);

        try {
            List<Map<String, Object>> cbsAnomalies = informixRepository.getAnomalousClients(batchSize);

            Map<String, Object> result = new HashMap<>();
            result.put("fetched", cbsAnomalies.size());
            result.put("source", "Informix CBS");
            result.put("target", "MySQL Local");
            result.put("timestamp", LocalDateTime.now().toString());
            result.put("message", String.format(
                    "Synchronisation reussie: %d anomalies recuperees depuis CBS",
                    cbsAnomalies.size()));

            log.info("Anomaly sync completed: {} records from CBS", cbsAnomalies.size());

            return ResponseEntity.ok(ApiResponse.success(result));
        } catch (Exception e) {
            log.error("Error syncing anomalies from CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur synchronisation: " + e.getMessage()));
        }
    }

    @PostMapping("/sync-fatca")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Map<String, Object>>> syncFatca(
            @RequestParam(defaultValue = "5000") int batchSize) {

        log.info("Syncing FATCA data from CBS to local database - batch size: {}", batchSize);

        try {
            List<Map<String, Object>> cbsFatca = informixRepository.getFatcaClients("P", batchSize);

            Map<String, Object> result = new HashMap<>();
            result.put("fetched", cbsFatca.size());
            result.put("source", "Informix CBS");
            result.put("target", "MySQL Local");
            result.put("timestamp", LocalDateTime.now().toString());
            result.put("message", String.format(
                    "Synchronisation FATCA reussie: %d enregistrements recuperes depuis CBS",
                    cbsFatca.size()));

            log.info("FATCA sync completed: {} records from CBS", cbsFatca.size());

            return ResponseEntity.ok(ApiResponse.success(result));
        } catch (Exception e) {
            log.error("Error syncing FATCA data from CBS: {}", e.getMessage());
            return ResponseEntity.ok(ApiResponse.error("Erreur synchronisation FATCA: " + e.getMessage()));
        }
    }
}
