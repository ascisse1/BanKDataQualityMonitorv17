package com.bsic.dataqualitybackend.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DuplicateStatsDto {
    private Integer totalDuplicates;
    private Integer pendingReview;
    private Integer confirmed;
    private Integer rejected;
    private Integer merged;
    private TypeStats byType;
    private Integer highConfidence;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class TypeStats {
        private Integer individual;
        private Integer corporate;
    }
}
