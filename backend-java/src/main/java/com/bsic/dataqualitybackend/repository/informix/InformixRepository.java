package com.bsic.dataqualitybackend.repository.informix;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Repository
@Slf4j
@ConditionalOnProperty(name = "app.features.informix-integration", havingValue = "true", matchIfMissing = false)
public class InformixRepository {

    private final JdbcTemplate informixJdbcTemplate;

    public InformixRepository(@Qualifier("informixJdbcTemplate") JdbcTemplate informixJdbcTemplate) {
        this.informixJdbcTemplate = informixJdbcTemplate;
    }

    public boolean testConnection() {
        try {
            Integer result = informixJdbcTemplate.queryForObject(
                    "SELECT FIRST 1 1 FROM systables",
                    Integer.class
            );
            log.info("Informix connection test successful");
            return result != null;
        } catch (Exception e) {
            log.error("Informix connection test failed: {}", e.getMessage());
            return false;
        }
    }

    public Map<String, Object> getClientById(String clientId) {
        String sql = """
            SELECT FIRST 1
                c.cli            AS client_id,
                c.nom            AS name,
                c.pre            AS firstname,
                c.sext           AS gender,
                CASE
                    WHEN c.tcli = '1' THEN c.dna
                    ELSE c.datc
                END              AS birth_date,
                c.viln           AS birth_city,
                c.depn           AS birth_department,
                c.payn           AS birth_country,
                c.tcli           AS client_type,
                c.nat            AS nationality,
                c.res            AS residence_country,
                c.age            AS agency_code,
                c.ges            AS manager_code,
                TRIM(NVL(a.adr1,'') || ' ' || NVL(a.adr2,'') || ' ' || NVL(a.adr3,'')) AS address,
                c.viln           AS city,
                c.depn           AS department,
                c.payn           AS country,
                a.cpos           AS postal_code,
                t.num            AS phone,
                e.email          AS email,
                c.tid            AS id_type,
                c.nid            AS id_number,
                c.did            AS id_issue_date,
                c.lid            AS id_issue_place,
                c.oid            AS id_issuing_authority,
                c.vid            AS id_expiry_date,
                c.nmer           AS mother_name,
                c.rso            AS company_name,
                c.sig            AS trade_name,
                c.fju            AS legal_form,
                c.nrc            AS trade_register_number,
                c.drc            AS trade_register_date,
                c.lrc            AS trade_register_place,
                c.sec            AS activity_code,
                c.nidf           AS vat_number,
                c.sitj           AS status,
                c.dou            AS opening_date,
                c.dmo            AS last_modified_date
            FROM bkcli c
            LEFT JOIN bkadcli a ON a.cli = c.cli AND a.typ = 'D'
            LEFT JOIN bktelcli t ON t.cli = c.cli AND t.typ = '001'
            LEFT JOIN bkemacli e ON e.cli = c.cli AND e.typ = '001'
            WHERE c.cli = ?
        """;

        try {
            return informixJdbcTemplate.queryForMap(sql, clientId);
        } catch (Exception e) {
            log.error("Error fetching client {} from CBS: {}", clientId, e.getMessage());
            throw new RuntimeException("Client not found in CBS", e);
        }
    }

    public List<Map<String, Object>> searchClients(String searchTerm, int limit) {
        String sql = """
            SELECT FIRST ?
                c.cli            AS client_id,
                c.nom            AS name,
                c.pre            AS firstname,
                c.tcli           AS client_type,
                c.age            AS agency_code,
                c.nat            AS nationality,
                t.num            AS phone,
                e.email          AS email,
                c.nid            AS id_number,
                c.rso            AS company_name,
                c.sitj           AS status
            FROM bkcli c
            LEFT JOIN bktelcli t ON t.cli = c.cli AND t.typ = '001'
            LEFT JOIN bkemacli e ON e.cli = c.cli AND e.typ = '001'
            WHERE c.nom LIKE ? OR c.pre LIKE ? OR c.cli LIKE ? OR c.nid LIKE ? OR c.rso LIKE ?
            ORDER BY c.nom, c.pre
        """;

        String pattern = "%" + searchTerm + "%";
        return informixJdbcTemplate.queryForList(sql, limit, pattern, pattern, pattern, pattern, pattern);
    }

    public Long getTotalClientsCount() {
        String sql = "SELECT COUNT(*) FROM bkcli";
        return informixJdbcTemplate.queryForObject(sql, Long.class);
    }

    public Map<String, Long> getClientStatistics() {
        String sql = """
            SELECT
                tcli as client_type,
                COUNT(*) as count
            FROM bkcli
            GROUP BY tcli
        """;

        List<Map<String, Object>> results = informixJdbcTemplate.queryForList(sql);
        return results.stream()
                .collect(Collectors.toMap(
                        row -> mapClientType(String.valueOf(row.get("client_type"))),
                        row -> ((Number) row.get("count")).longValue()
                ));
    }

    public List<Map<String, Object>> getAnomalousClients(int limit) {
        String sql = """
            SELECT FIRST ?
                c.cli as client_id,
                c.nom as name,
                c.pre as firstname,
                c.tcli as client_type,
                c.age as agency_code,
                c.nat as nationality,
                c.nid as id_number,
                c.tid as id_type,
                c.vid as id_expiry_date,
                t.num as phone,
                e.email as email,
                TRIM(NVL(a.adr1,'') || ' ' || NVL(a.adr2,'') || ' ' || NVL(a.adr3,'')) as address,
                CASE WHEN c.tcli = '1' THEN c.dna ELSE c.datc END as birth_date,
                c.rso as company_name,
                c.nrc as trade_register_number,
                CASE
                    WHEN c.nom IS NULL OR TRIM(c.nom) = '' THEN 'NOM_MANQUANT'
                    WHEN c.tcli = '1' AND (c.pre IS NULL OR TRIM(c.pre) = '') THEN 'PRENOM_MANQUANT'
                    WHEN (a.adr1 IS NULL OR TRIM(a.adr1) = '') AND (a.adr2 IS NULL OR TRIM(a.adr2) = '') THEN 'ADRESSE_MANQUANTE'
                    WHEN t.num IS NULL OR TRIM(t.num) = '' THEN 'TELEPHONE_MANQUANT'
                    WHEN e.email IS NULL OR TRIM(e.email) = '' THEN 'EMAIL_MANQUANT'
                    WHEN c.nid IS NULL OR TRIM(c.nid) = '' THEN 'PIECE_IDENTITE_MANQUANTE'
                    WHEN c.vid IS NOT NULL AND c.vid < TODAY THEN 'PIECE_IDENTITE_EXPIREE'
                    WHEN c.tcli = '1' AND c.dna IS NULL THEN 'DATE_NAISSANCE_MANQUANTE'
                    WHEN c.tcli IN ('2', '3') AND (c.rso IS NULL OR TRIM(c.rso) = '') THEN 'RAISON_SOCIALE_MANQUANTE'
                    WHEN c.tcli IN ('2', '3') AND (c.nrc IS NULL OR TRIM(c.nrc) = '') THEN 'REGISTRE_COMMERCE_MANQUANT'
                    WHEN c.nat IS NULL OR TRIM(c.nat) = '' THEN 'NATIONALITE_MANQUANTE'
                    ELSE 'AUTRE_ANOMALIE'
                END as anomaly_type,
                CASE
                    WHEN c.nom IS NULL OR TRIM(c.nom) = '' THEN 'CRITIQUE'
                    WHEN c.nid IS NULL OR TRIM(c.nid) = '' THEN 'CRITIQUE'
                    WHEN c.vid IS NOT NULL AND c.vid < TODAY THEN 'ELEVEE'
                    WHEN c.tcli IN ('2', '3') AND (c.nrc IS NULL OR TRIM(c.nrc) = '') THEN 'ELEVEE'
                    WHEN (a.adr1 IS NULL OR TRIM(a.adr1) = '') AND (a.adr2 IS NULL OR TRIM(a.adr2) = '') THEN 'MOYENNE'
                    WHEN t.num IS NULL OR TRIM(t.num) = '' THEN 'BASSE'
                    WHEN e.email IS NULL OR TRIM(e.email) = '' THEN 'BASSE'
                    ELSE 'BASSE'
                END as severity
            FROM bkcli c
            LEFT JOIN bkadcli a ON a.cli = c.cli AND a.typ = 'D'
            LEFT JOIN bktelcli t ON t.cli = c.cli AND t.typ = '001'
            LEFT JOIN bkemacli e ON e.cli = c.cli AND e.typ = '001'
            WHERE
                c.nom IS NULL OR TRIM(c.nom) = '' OR
                (c.tcli = '1' AND (c.pre IS NULL OR TRIM(c.pre) = '')) OR
                ((a.adr1 IS NULL OR TRIM(a.adr1) = '') AND (a.adr2 IS NULL OR TRIM(a.adr2) = '')) OR
                t.num IS NULL OR TRIM(t.num) = '' OR
                e.email IS NULL OR TRIM(e.email) = '' OR
                c.nid IS NULL OR TRIM(c.nid) = '' OR
                (c.vid IS NOT NULL AND c.vid < TODAY) OR
                (c.tcli = '1' AND c.dna IS NULL) OR
                (c.tcli IN ('2', '3') AND (c.rso IS NULL OR TRIM(c.rso) = '')) OR
                (c.tcli IN ('2', '3') AND (c.nrc IS NULL OR TRIM(c.nrc) = '')) OR
                c.nat IS NULL OR TRIM(c.nat) = ''
            ORDER BY
                CASE
                    WHEN c.nom IS NULL OR TRIM(c.nom) = '' THEN 1
                    WHEN c.nid IS NULL OR TRIM(c.nid) = '' THEN 2
                    WHEN c.vid IS NOT NULL AND c.vid < TODAY THEN 3
                    ELSE 4
                END,
                c.cli
        """;

        return informixJdbcTemplate.queryForList(sql, limit);
    }

    public List<Map<String, Object>> getAnomaliesByAgency(String agencyCode, int limit) {
        String sql = """
            SELECT FIRST ?
                cli as client_id,
                nom as name,
                pre as firstname,
                tcli as client_type,
                age as agency_code,
                nat as nationality,
                nid as id_number,
                tid as id_type,
                vid as id_expiry_date,
                tel as phone,
                ema as email,
                adr as address,
                CASE
                    WHEN nom IS NULL OR TRIM(nom) = '' THEN 'NOM_MANQUANT'
                    WHEN tcli = '1' AND (pre IS NULL OR TRIM(pre) = '') THEN 'PRENOM_MANQUANT'
                    WHEN adr IS NULL OR TRIM(adr) = '' THEN 'ADRESSE_MANQUANTE'
                    WHEN nid IS NULL OR TRIM(nid) = '' THEN 'PIECE_IDENTITE_MANQUANTE'
                    WHEN vid IS NOT NULL AND vid < TODAY THEN 'PIECE_IDENTITE_EXPIREE'
                    ELSE 'AUTRE_ANOMALIE'
                END as anomaly_type
            FROM bkcli
            WHERE age = ? AND (
                nom IS NULL OR TRIM(nom) = '' OR
                (tcli = '1' AND (pre IS NULL OR TRIM(pre) = '')) OR
                adr IS NULL OR TRIM(adr) = '' OR
                nid IS NULL OR TRIM(nid) = '' OR
                (vid IS NOT NULL AND vid < TODAY)
            )
            ORDER BY cli
        """;

        return informixJdbcTemplate.queryForList(sql, limit, agencyCode);
    }

    public List<Map<String, Object>> getFatcaClients(String status, int limit) {
        String sql = """
            SELECT FIRST ?
                cli as client_id,
                nom as name,
                pre as firstname,
                tcli as client_type,
                nat as nationality,
                res as residence_country,
                payn as birth_country,
                sta_fat as fatca_status,
                dat_fat as fatca_date,
                age as agency_code,
                nid as id_number,
                tid as id_type,
                rso as company_name,
                ind_ppe as pep_indicator
            FROM bkcli
            WHERE sta_fat = ?
            ORDER BY dat_fat DESC, nom
        """;

        return informixJdbcTemplate.queryForList(sql, limit, status);
    }

    public List<Map<String, Object>> getUsPersons(int limit) {
        String sql = """
            SELECT FIRST ?
                cli as client_id,
                nom as name,
                pre as firstname,
                tcli as client_type,
                nat as nationality,
                res as residence_country,
                payn as birth_country,
                sta_fat as fatca_status,
                dat_fat as fatca_date,
                age as agency_code,
                nid as id_number,
                rso as company_name,
                CASE
                    WHEN nat = 'USA' OR nat = 'US' THEN 'NATIONALITE_US'
                    WHEN res = 'USA' OR res = 'US' THEN 'RESIDENCE_US'
                    WHEN payn = 'USA' OR payn = 'US' THEN 'NAISSANCE_US'
                    ELSE 'INDICATEUR_US'
                END as us_indicator_type
            FROM bkcli
            WHERE
                nat IN ('USA', 'US') OR
                res IN ('USA', 'US') OR
                payn IN ('USA', 'US')
            ORDER BY nom, pre
        """;

        return informixJdbcTemplate.queryForList(sql, limit);
    }

    public List<Map<String, Object>> getPepClients(int limit) {
        String sql = """
            SELECT FIRST ?
                cli as client_id,
                nom as name,
                pre as firstname,
                tcli as client_type,
                nat as nationality,
                age as agency_code,
                ind_ppe as pep_indicator,
                sta as status,
                rso as company_name
            FROM bkcli
            WHERE ind_ppe = 'O' OR ind_ppe = 'Y' OR ind_ppe = '1'
            ORDER BY nom, pre
        """;

        return informixJdbcTemplate.queryForList(sql, limit);
    }

    public List<Map<String, Object>> getExpiredDocuments(int limit) {
        String sql = """
            SELECT FIRST ?
                cli as client_id,
                nom as name,
                pre as firstname,
                tcli as client_type,
                age as agency_code,
                tid as id_type,
                nid as id_number,
                did as id_issue_date,
                vid as id_expiry_date,
                lid as id_issue_place,
                (TODAY - vid) as days_expired
            FROM bkcli
            WHERE vid IS NOT NULL AND vid < TODAY
            ORDER BY vid ASC
        """;

        return informixJdbcTemplate.queryForList(sql, limit);
    }

    public List<Map<String, Object>> getPotentialDuplicates(int limit) {
        String sql = """
            SELECT FIRST ?
                a.cli as client_id_1,
                b.cli as client_id_2,
                a.nom as name_1,
                b.nom as name_2,
                a.pre as firstname_1,
                b.pre as firstname_2,
                a.dna as birth_date_1,
                b.dna as birth_date_2,
                a.nid as id_number_1,
                b.nid as id_number_2,
                a.nmer as mother_name_1,
                b.nmer as mother_name_2,
                a.age as agency_1,
                b.age as agency_2,
                CASE
                    WHEN a.nid = b.nid AND a.nid IS NOT NULL THEN 'MEME_PIECE_IDENTITE'
                    WHEN a.nom = b.nom AND a.pre = b.pre AND a.dna = b.dna THEN 'MEME_NOM_PRENOM_DATE'
                    WHEN a.nom = b.nom AND a.nmer = b.nmer THEN 'MEME_NOM_MERE'
                    ELSE 'SIMILITUDE_ELEVEE'
                END as duplicate_reason
            FROM bkcli a, bkcli b
            WHERE a.cli < b.cli
            AND (
                (a.nid = b.nid AND a.nid IS NOT NULL AND TRIM(a.nid) != '') OR
                (a.nom = b.nom AND a.pre = b.pre AND a.dna = b.dna AND a.nom IS NOT NULL) OR
                (a.nom = b.nom AND a.nmer = b.nmer AND a.nmer IS NOT NULL AND TRIM(a.nmer) != '')
            )
            ORDER BY a.nom, a.pre
        """;

        return informixJdbcTemplate.queryForList(sql, limit);
    }

    public List<Map<String, Object>> getClientsByAgency(String agencyCode, int limit) {
        String sql = """
            SELECT FIRST ?
                cli as client_id,
                nom as name,
                pre as firstname,
                tcli as client_type,
                age as agency_code,
                ges as manager_code,
                nat as nationality,
                tel as phone,
                ema as email,
                sta as status,
                dou as opening_date
            FROM bkcli
            WHERE age = ?
            ORDER BY nom, pre
        """;

        return informixJdbcTemplate.queryForList(sql, limit, agencyCode);
    }

    public Map<String, Object> getAgencyStatistics(String agencyCode) {
        String sql = """
            SELECT
                COUNT(*) as total_clients,
                SUM(CASE WHEN tcli = '1' THEN 1 ELSE 0 END) as particuliers,
                SUM(CASE WHEN tcli = '2' THEN 1 ELSE 0 END) as societes,
                SUM(CASE WHEN tcli = '3' THEN 1 ELSE 0 END) as entreprises_individuelles,
                SUM(CASE WHEN sta_fat = 'P' THEN 1 ELSE 0 END) as fatca_pending,
                SUM(CASE WHEN sta_fat = 'C' THEN 1 ELSE 0 END) as fatca_compliant,
                SUM(CASE WHEN sta_fat = 'N' THEN 1 ELSE 0 END) as fatca_non_compliant,
                SUM(CASE WHEN ind_ppe = 'O' OR ind_ppe = 'Y' THEN 1 ELSE 0 END) as pep_count,
                SUM(CASE WHEN vid IS NOT NULL AND vid < TODAY THEN 1 ELSE 0 END) as expired_documents
            FROM bkcli
            WHERE age = ?
        """;

        try {
            return informixJdbcTemplate.queryForMap(sql, agencyCode);
        } catch (Exception e) {
            log.error("Error fetching agency statistics for {}: {}", agencyCode, e.getMessage());
            throw new RuntimeException("Failed to get agency statistics", e);
        }
    }

    public Map<String, Object> getGlobalStatistics() {
        String sql = """
            SELECT
                COUNT(*) as total_clients,
                SUM(CASE WHEN tcli = '1' THEN 1 ELSE 0 END) as particuliers,
                SUM(CASE WHEN tcli = '2' THEN 1 ELSE 0 END) as societes,
                SUM(CASE WHEN tcli = '3' THEN 1 ELSE 0 END) as entreprises_individuelles,
                SUM(CASE WHEN sta_fat = 'P' THEN 1 ELSE 0 END) as fatca_pending,
                SUM(CASE WHEN sta_fat = 'C' THEN 1 ELSE 0 END) as fatca_compliant,
                SUM(CASE WHEN sta_fat = 'N' THEN 1 ELSE 0 END) as fatca_non_compliant,
                SUM(CASE WHEN sta_fat = 'R' THEN 1 ELSE 0 END) as fatca_review,
                SUM(CASE WHEN ind_ppe = 'O' OR ind_ppe = 'Y' THEN 1 ELSE 0 END) as pep_count,
                SUM(CASE WHEN vid IS NOT NULL AND vid < TODAY THEN 1 ELSE 0 END) as expired_documents,
                SUM(CASE WHEN nat IN ('USA', 'US') OR res IN ('USA', 'US') THEN 1 ELSE 0 END) as us_persons,
                SUM(CASE WHEN nom IS NULL OR TRIM(nom) = '' THEN 1 ELSE 0 END) as missing_names,
                SUM(CASE WHEN nid IS NULL OR TRIM(nid) = '' THEN 1 ELSE 0 END) as missing_id_numbers,
                SUM(CASE WHEN adr IS NULL OR TRIM(adr) = '' THEN 1 ELSE 0 END) as missing_addresses
            FROM bkcli
        """;

        try {
            return informixJdbcTemplate.queryForMap(sql);
        } catch (Exception e) {
            log.error("Error fetching global statistics: {}", e.getMessage());
            throw new RuntimeException("Failed to get global statistics", e);
        }
    }

    public List<Map<String, Object>> getAnomalyStatisticsByAgency() {
        String sql = """
            SELECT
                age as agency_code,
                COUNT(*) as total_anomalies,
                SUM(CASE WHEN nom IS NULL OR TRIM(nom) = '' THEN 1 ELSE 0 END) as nom_manquant,
                SUM(CASE WHEN nid IS NULL OR TRIM(nid) = '' THEN 1 ELSE 0 END) as id_manquant,
                SUM(CASE WHEN vid IS NOT NULL AND vid < TODAY THEN 1 ELSE 0 END) as id_expire,
                SUM(CASE WHEN adr IS NULL OR TRIM(adr) = '' THEN 1 ELSE 0 END) as adresse_manquante,
                SUM(CASE WHEN tel IS NULL OR TRIM(tel) = '' THEN 1 ELSE 0 END) as telephone_manquant
            FROM bkcli
            WHERE
                nom IS NULL OR TRIM(nom) = '' OR
                nid IS NULL OR TRIM(nid) = '' OR
                (vid IS NOT NULL AND vid < TODAY) OR
                adr IS NULL OR TRIM(adr) = '' OR
                tel IS NULL OR TRIM(tel) = ''
            GROUP BY age
            ORDER BY total_anomalies DESC
        """;

        return informixJdbcTemplate.queryForList(sql);
    }

    public boolean updateClient(String clientId, Map<String, Object> updates) {
        try {
            StringBuilder sql = new StringBuilder("UPDATE bkcli SET ");
            List<Object> params = new java.util.ArrayList<>();

            boolean first = true;
            for (Map.Entry<String, Object> entry : updates.entrySet()) {
                if (!first) sql.append(", ");
                sql.append(entry.getKey()).append(" = ?");
                params.add(entry.getValue());
                first = false;
            }

            sql.append(", dmo = TODAY WHERE cli = ?");
            params.add(clientId);

            int rowsAffected = informixJdbcTemplate.update(sql.toString(), params.toArray());
            log.info("Updated client {} in CBS, rows affected: {}", clientId, rowsAffected);

            return rowsAffected > 0;
        } catch (Exception e) {
            log.error("Error updating client {} in CBS: {}", clientId, e.getMessage());
            throw new RuntimeException("Failed to update client in CBS", e);
        }
    }

    public Map<String, Object> executeCustomQuery(String sql, Object... params) {
        try {
            return informixJdbcTemplate.queryForMap(sql, params);
        } catch (Exception e) {
            log.error("Error executing custom query: {}", e.getMessage());
            throw new RuntimeException("Query execution failed", e);
        }
    }

    public List<Map<String, Object>> executeCustomQueryList(String sql, Object... params) {
        try {
            return informixJdbcTemplate.queryForList(sql, params);
        } catch (Exception e) {
            log.error("Error executing custom query: {}", e.getMessage());
            throw new RuntimeException("Query execution failed", e);
        }
    }

    private String mapClientType(String tcli) {
        return switch (tcli) {
            case "1" -> "Particulier";
            case "2" -> "Société";
            case "3" -> "Entreprise individuelle";
            default -> "Autre (" + tcli + ")";
        };
    }
}
