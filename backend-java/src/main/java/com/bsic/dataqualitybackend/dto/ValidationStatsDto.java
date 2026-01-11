package com.bsic.dataqualitybackend.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ValidationStatsDto {
    private Integer totalPending;
    private Integer approvedToday;
    private Integer rejectedToday;
    private Double averageValidationTime;
    private List<AgencyStats> byAgency;
    private List<PriorityStats> byPriority;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class AgencyStats {
        private String agencyCode;
        private String agencyName;
        private Integer pending;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PriorityStats {
        private String priority;
        private Integer count;
    }
}
