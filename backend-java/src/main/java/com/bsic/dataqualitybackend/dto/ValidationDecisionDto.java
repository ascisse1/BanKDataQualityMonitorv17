package com.bsic.dataqualitybackend.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ValidationDecisionDto {
    private Long id;
    private Long validationId;
    private String decision;
    private String validatorId;
    private String validatorName;
    private String validatorRole;
    private String comments;
    private LocalDateTime validatedAt;
    private Long ticketId;
    private String clientId;
    private String clientName;
}
