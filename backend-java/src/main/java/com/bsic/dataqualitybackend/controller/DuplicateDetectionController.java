package com.bsic.dataqualitybackend.controller;

import com.bsic.dataqualitybackend.dto.ApiResponse;
import com.bsic.dataqualitybackend.dto.DuplicateCandidateDto;
import com.bsic.dataqualitybackend.dto.DuplicateStatsDto;
import com.bsic.dataqualitybackend.service.DuplicateDetectionService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@Slf4j
@RestController
@RequestMapping("/api/duplicates")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class DuplicateDetectionController {

    private final DuplicateDetectionService duplicateDetectionService;

    @GetMapping("/pending")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<List<DuplicateCandidateDto>>> getPendingDuplicates(
            @RequestParam(required = false) String clientType) {

        log.info("Getting pending duplicates - client type: {}", clientType);
        List<DuplicateCandidateDto> duplicates = duplicateDetectionService.getPendingDuplicates(clientType);

        return ResponseEntity.ok(ApiResponse.success(duplicates));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<DuplicateCandidateDto>> getDuplicateById(
            @PathVariable Long id) {

        log.info("Getting duplicate by id: {}", id);
        DuplicateCandidateDto duplicate = duplicateDetectionService.getDuplicateById(id);

        return ResponseEntity.ok(ApiResponse.success(duplicate));
    }

    @PostMapping("/run-detection")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Map<String, Integer>>> runDuplicateDetection(
            @RequestBody RunDetectionRequest request) {

        log.info("Running duplicate detection - type: {}, batch size: {}",
                request.getClientType(), request.getBatchSize());

        Map<String, Integer> result = duplicateDetectionService.runDetection(
                request.getClientType(),
                request.getBatchSize() != null ? request.getBatchSize() : 1000
        );

        return ResponseEntity.ok(ApiResponse.success(
                String.format("Détection terminée: %d doublons détectés sur %d clients analysés",
                        result.get("detected"), result.get("processed")),
                result));
    }

    @PostMapping("/{id}/confirm")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Void>> confirmDuplicate(
            @PathVariable Long id,
            @RequestBody ReviewRequest request) {

        log.info("Confirming duplicate: {} by user: {}", id, request.getUserId());

        duplicateDetectionService.confirmDuplicate(id, request.getUserId(), request.getComments());

        return ResponseEntity.ok(ApiResponse.success(
                "Doublon confirmé avec succès. Un ticket sera créé pour traiter cette anomalie.", null));
    }

    @PostMapping("/{id}/reject")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<Void>> rejectDuplicate(
            @PathVariable Long id,
            @RequestBody ReviewRequest request) {

        log.info("Rejecting duplicate: {} by user: {}", id, request.getUserId());

        duplicateDetectionService.rejectDuplicate(id, request.getUserId(), request.getReason());

        return ResponseEntity.ok(ApiResponse.success(
                "Doublon rejeté. Ces clients ne seront plus marqués comme doublons potentiels.", null));
    }

    @PostMapping("/{id}/merge")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> mergeDuplicates(
            @PathVariable Long id,
            @RequestBody MergeRequest request) {

        log.info("Merging duplicate: {} - keeping: {}, merging: {}",
                id, request.getKeepClientId(), request.getMergeClientId());

        duplicateDetectionService.mergeDuplicates(
                id,
                request.getKeepClientId(),
                request.getMergeClientId(),
                request.getUserId(),
                request.getComments()
        );

        return ResponseEntity.ok(ApiResponse.success(
                "Fusion des clients effectuée avec succès. L'historique a été consolidé.", null));
    }

    @GetMapping("/stats")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<DuplicateStatsDto>> getDuplicateStats() {
        log.info("Getting duplicate stats");

        DuplicateStatsDto stats = duplicateDetectionService.getStats();

        return ResponseEntity.ok(ApiResponse.success(stats));
    }

    @PostMapping("/detect")
    @PreAuthorize("hasAnyRole('ADMIN', 'AUDITOR')")
    public ResponseEntity<ApiResponse<List<DuplicateCandidateDto>>> detectDuplicates(
            @RequestParam(required = false) String clientType,
            @RequestParam(required = false, defaultValue = "75") int minScore) {

        log.info("Detecting duplicates - type: {}, min score: {}", clientType, minScore);

        List<DuplicateCandidateDto> duplicates = duplicateDetectionService.detectDuplicates(clientType, minScore);

        return ResponseEntity.ok(ApiResponse.success(duplicates));
    }

    public static class RunDetectionRequest {
        private String clientType;
        private Integer batchSize;

        public String getClientType() { return clientType; }
        public void setClientType(String clientType) { this.clientType = clientType; }

        public Integer getBatchSize() { return batchSize; }
        public void setBatchSize(Integer batchSize) { this.batchSize = batchSize; }
    }

    public static class ReviewRequest {
        private String userId;
        private String comments;
        private String reason;

        public String getUserId() { return userId; }
        public void setUserId(String userId) { this.userId = userId; }

        public String getComments() { return comments; }
        public void setComments(String comments) { this.comments = comments; }

        public String getReason() { return reason; }
        public void setReason(String reason) { this.reason = reason; }
    }

    public static class MergeRequest {
        private String keepClientId;
        private String mergeClientId;
        private String userId;
        private String comments;

        public String getKeepClientId() { return keepClientId; }
        public void setKeepClientId(String keepClientId) { this.keepClientId = keepClientId; }

        public String getMergeClientId() { return mergeClientId; }
        public void setMergeClientId(String mergeClientId) { this.mergeClientId = mergeClientId; }

        public String getUserId() { return userId; }
        public void setUserId(String userId) { this.userId = userId; }

        public String getComments() { return comments; }
        public void setComments(String comments) { this.comments = comments; }
    }
}
