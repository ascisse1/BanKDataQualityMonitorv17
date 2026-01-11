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
public class PendingValidationDto {
    private Long id;
    private Long ticketId;
    private String clientId;
    private String clientName;
    private String agentId;
    private String agentName;
    private String agencyCode;
    private String agencyName;
    private List<CorrectionItemDto> corrections;
    private List<DocumentDto> documents;
    private LocalDateTime createdAt;
    private LocalDateTime submittedAt;
    private String status;
    private String priority;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class CorrectionItemDto {
        private String field;
        private String fieldLabel;
        private String oldValue;
        private String newValue;
        private String anomalyType;
        private String severity;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class DocumentDto {
        private Long id;
        private String name;
        private String type;
        private String url;
        private LocalDateTime uploadedAt;
    }
}
