package com.bsic.dataqualitybackend.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DuplicateCandidateDto {
    private Long id;
    private String clientId1;
    private String clientId2;
    private String clientName1;
    private String clientName2;
    private Double similarityScore;
    private List<String> matchingFields;
    private String clientType;
    private String status;
    private LocalDateTime createdAt;
    private LocalDateTime reviewedAt;
    private String reviewedBy;
    private ClientDetails client1;
    private ClientDetails client2;
    private SimilarityAnalysis similarityAnalysis;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ClientDetails {
        private String id;
        private String nom;
        private String pre;
        private String nid;
        private String dna;
        private String tel;
        private String email;
        private String adr;
        private String nomMere;
        private String rccm;
        private String raisonSociale;
        private String formeJuridique;
        private String numCompte;
        private String agence;
        private LocalDateTime createdAt;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class SimilarityAnalysis {
        private Double overallScore;
        private List<FieldScore> fieldScores;
        private List<String> matchingFields;
        private List<String> suspiciousPatterns;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class FieldScore {
        private String field;
        private Double score;
        private String value1;
        private String value2;
    }
}
