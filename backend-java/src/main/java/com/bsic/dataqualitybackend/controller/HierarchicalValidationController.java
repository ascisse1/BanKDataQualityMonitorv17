package com.bsic.dataqualitybackend.controller;

import com.bsic.dataqualitybackend.dto.ApiResponse;
import com.bsic.dataqualitybackend.dto.ValidationDecisionDto;
import com.bsic.dataqualitybackend.dto.PendingValidationDto;
import com.bsic.dataqualitybackend.dto.ValidationStatsDto;
import com.bsic.dataqualitybackend.service.HierarchicalValidationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Slf4j
@RestController
@RequestMapping("/api/validations")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class HierarchicalValidationController {

    private final HierarchicalValidationService validationService;

    @GetMapping("/pending")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<List<PendingValidationDto>>> getPendingValidations(
            @RequestParam(required = false) String agencyCode,
            @RequestParam(required = false) String priority,
            @RequestParam(required = false) String agentId) {

        log.info("Getting pending validations - agency: {}, priority: {}, agent: {}",
                agencyCode, priority, agentId);

        List<PendingValidationDto> validations = validationService.getPendingValidations(
                agencyCode, priority, agentId);

        return ResponseEntity.ok(ApiResponse.success(validations));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<PendingValidationDto>> getValidationById(
            @PathVariable Long id) {

        log.info("Getting validation by id: {}", id);
        PendingValidationDto validation = validationService.getValidationById(id);

        return ResponseEntity.ok(ApiResponse.success(validation));
    }

    @PostMapping("/approve")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Void>> approveValidation(
            @RequestBody ValidationDecisionDto decision) {

        log.info("Approving validation: {} by validator: {}",
                decision.getValidationId(), decision.getValidatorName());

        validationService.approveValidation(decision);

        return ResponseEntity.ok(ApiResponse.success(
                "Validation approuvée avec succès. Le workflow RPA va être déclenché.", null));
    }

    @PostMapping("/reject")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Void>> rejectValidation(
            @RequestBody ValidationDecisionDto decision) {

        log.info("Rejecting validation: {} by validator: {}",
                decision.getValidationId(), decision.getValidatorName());

        if (decision.getComments() == null || decision.getComments().trim().isEmpty()) {
            return ResponseEntity.badRequest().body(
                    ApiResponse.error("Le motif du refus est obligatoire"));
        }

        validationService.rejectValidation(decision);

        return ResponseEntity.ok(ApiResponse.success(
                "Validation refusée. L'agent sera notifié pour retravailler les corrections.", null));
    }

    @PostMapping("/submit")
    @PreAuthorize("hasRole('AGENCY_USER')")
    public ResponseEntity<ApiResponse<Void>> submitForValidation(
            @RequestBody SubmitValidationRequest request) {

        log.info("Submitting ticket {} for validation by agent: {}",
                request.getTicketId(), request.getAgentId());

        validationService.submitForValidation(
                request.getTicketId(),
                request.getClientId(),
                request.getAgentId(),
                request.getCorrections(),
                request.getDocumentIds()
        );

        return ResponseEntity.ok(ApiResponse.success(
                "Demande de validation soumise avec succès. En attente d'approbation du superviseur.", null));
    }

    @GetMapping("/history")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<List<ValidationDecisionDto>>> getValidationHistory(
            @RequestParam(required = false) Long ticketId,
            @RequestParam(required = false) String clientId,
            @RequestParam(required = false) String agencyCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {

        log.info("Getting validation history - ticket: {}, client: {}, agency: {}",
                ticketId, clientId, agencyCode);

        List<ValidationDecisionDto> history = validationService.getValidationHistory(
                ticketId, clientId, agencyCode, startDate, endDate);

        return ResponseEntity.ok(ApiResponse.success(history));
    }

    @GetMapping("/stats")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<ValidationStatsDto>> getValidationStats(
            @RequestParam(required = false) String agencyCode) {

        log.info("Getting validation stats for agency: {}", agencyCode);
        ValidationStatsDto stats = validationService.getValidationStats(agencyCode);

        return ResponseEntity.ok(ApiResponse.success(stats));
    }

    public static class SubmitValidationRequest {
        private Long ticketId;
        private String clientId;
        private String agentId;
        private List<CorrectionItem> corrections;
        private List<Long> documentIds;

        public Long getTicketId() { return ticketId; }
        public void setTicketId(Long ticketId) { this.ticketId = ticketId; }

        public String getClientId() { return clientId; }
        public void setClientId(String clientId) { this.clientId = clientId; }

        public String getAgentId() { return agentId; }
        public void setAgentId(String agentId) { this.agentId = agentId; }

        public List<CorrectionItem> getCorrections() { return corrections; }
        public void setCorrections(List<CorrectionItem> corrections) { this.corrections = corrections; }

        public List<Long> getDocumentIds() { return documentIds; }
        public void setDocumentIds(List<Long> documentIds) { this.documentIds = documentIds; }
    }

    public static class CorrectionItem {
        private String field;
        private String fieldLabel;
        private String oldValue;
        private String newValue;
        private String anomalyType;
        private String severity;

        public String getField() { return field; }
        public void setField(String field) { this.field = field; }

        public String getFieldLabel() { return fieldLabel; }
        public void setFieldLabel(String fieldLabel) { this.fieldLabel = fieldLabel; }

        public String getOldValue() { return oldValue; }
        public void setOldValue(String oldValue) { this.oldValue = oldValue; }

        public String getNewValue() { return newValue; }
        public void setNewValue(String newValue) { this.newValue = newValue; }

        public String getAnomalyType() { return anomalyType; }
        public void setAnomalyType(String anomalyType) { this.anomalyType = anomalyType; }

        public String getSeverity() { return severity; }
        public void setSeverity(String severity) { this.severity = severity; }
    }
}
