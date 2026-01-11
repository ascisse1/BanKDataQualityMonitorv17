package com.bsic.dataqualitybackend.service;

import com.bsic.dataqualitybackend.dto.DuplicateCandidateDto;
import com.bsic.dataqualitybackend.dto.DuplicateStatsDto;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class DuplicateDetectionService {

    private static final double MIN_SIMILARITY_THRESHOLD = 75.0;
    private static final double HIGH_CONFIDENCE_THRESHOLD = 90.0;

    private final List<DuplicateCandidateDto> duplicatesCache = new ArrayList<>();

    @Transactional(readOnly = true)
    public List<DuplicateCandidateDto> getPendingDuplicates(String clientType) {
        log.info("Fetching pending duplicates for client type: {}", clientType);

        return duplicatesCache.stream()
                .filter(d -> "pending".equals(d.getStatus()))
                .filter(d -> clientType == null || clientType.equals(d.getClientType()))
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public DuplicateCandidateDto getDuplicateById(Long id) {
        return duplicatesCache.stream()
                .filter(d -> d.getId().equals(id))
                .findFirst()
                .orElseThrow(() -> new RuntimeException("Duplicate not found with id: " + id));
    }

    @Transactional
    public Map<String, Integer> runDetection(String clientType, int batchSize) {
        log.info("Running duplicate detection for {} clients (type: {})", batchSize, clientType);

        int processed = 0;
        int detected = 0;

        List<Map<String, String>> clients = generateMockClients(clientType, batchSize);

        for (int i = 0; i < clients.size(); i++) {
            for (int j = i + 1; j < clients.size(); j++) {
                Map<String, String> client1 = clients.get(i);
                Map<String, String> client2 = clients.get(j);

                double similarity = calculateSimilarity(client1, client2);

                if (similarity >= MIN_SIMILARITY_THRESHOLD) {
                    DuplicateCandidateDto duplicate = createDuplicateCandidate(
                            client1, client2, similarity, clientType);
                    duplicatesCache.add(duplicate);
                    detected++;
                }

                processed++;
            }
        }

        log.info("Detection completed: {} duplicates detected from {} comparisons", detected, processed);

        Map<String, Integer> result = new HashMap<>();
        result.put("detected", detected);
        result.put("processed", clients.size());

        return result;
    }

    @Transactional
    public void confirmDuplicate(Long id, String userId, String comments) {
        log.info("Confirming duplicate: {} by user: {}", id, userId);

        DuplicateCandidateDto duplicate = getDuplicateById(id);
        duplicate.setStatus("confirmed");
        duplicate.setReviewedAt(LocalDateTime.now());
        duplicate.setReviewedBy(userId);

        log.info("Duplicate confirmed successfully");
    }

    @Transactional
    public void rejectDuplicate(Long id, String userId, String reason) {
        log.info("Rejecting duplicate: {} by user: {}", id, userId);

        DuplicateCandidateDto duplicate = getDuplicateById(id);
        duplicate.setStatus("rejected");
        duplicate.setReviewedAt(LocalDateTime.now());
        duplicate.setReviewedBy(userId);

        log.info("Duplicate rejected successfully");
    }

    @Transactional
    public void mergeDuplicates(Long id, String keepClientId, String mergeClientId,
                               String userId, String comments) {
        log.info("Merging duplicate: {} - keeping: {}, merging: {}", id, keepClientId, mergeClientId);

        DuplicateCandidateDto duplicate = getDuplicateById(id);
        duplicate.setStatus("merged");
        duplicate.setReviewedAt(LocalDateTime.now());
        duplicate.setReviewedBy(userId);

        log.info("Duplicate merged successfully");
    }

    @Transactional(readOnly = true)
    public DuplicateStatsDto getStats() {
        long totalDuplicates = duplicatesCache.size();
        long pendingReview = duplicatesCache.stream()
                .filter(d -> "pending".equals(d.getStatus()))
                .count();
        long confirmed = duplicatesCache.stream()
                .filter(d -> "confirmed".equals(d.getStatus()))
                .count();
        long rejected = duplicatesCache.stream()
                .filter(d -> "rejected".equals(d.getStatus()))
                .count();
        long merged = duplicatesCache.stream()
                .filter(d -> "merged".equals(d.getStatus()))
                .count();
        long highConfidence = duplicatesCache.stream()
                .filter(d -> d.getSimilarityScore() >= HIGH_CONFIDENCE_THRESHOLD)
                .count();

        long individual = duplicatesCache.stream()
                .filter(d -> "individual".equals(d.getClientType()))
                .count();
        long corporate = duplicatesCache.stream()
                .filter(d -> "corporate".equals(d.getClientType()))
                .count();

        return DuplicateStatsDto.builder()
                .totalDuplicates((int) totalDuplicates)
                .pendingReview((int) pendingReview)
                .confirmed((int) confirmed)
                .rejected((int) rejected)
                .merged((int) merged)
                .highConfidence((int) highConfidence)
                .byType(DuplicateStatsDto.TypeStats.builder()
                        .individual((int) individual)
                        .corporate((int) corporate)
                        .build())
                .build();
    }

    @Transactional(readOnly = true)
    public List<DuplicateCandidateDto> detectDuplicates(String clientType, int minScore) {
        return duplicatesCache.stream()
                .filter(d -> clientType == null || clientType.equals(d.getClientType()))
                .filter(d -> d.getSimilarityScore() >= minScore)
                .collect(Collectors.toList());
    }

    private DuplicateCandidateDto createDuplicateCandidate(
            Map<String, String> client1,
            Map<String, String> client2,
            double similarity,
            String clientType) {

        List<String> matchingFields = new ArrayList<>();
        if (isSimilar(client1.get("nom"), client2.get("nom"))) matchingFields.add("nom");
        if (isSimilar(client1.get("pre"), client2.get("pre"))) matchingFields.add("pre");
        if (Objects.equals(client1.get("nid"), client2.get("nid"))) matchingFields.add("nid");
        if (Objects.equals(client1.get("dna"), client2.get("dna"))) matchingFields.add("dna");
        if (Objects.equals(client1.get("tel"), client2.get("tel"))) matchingFields.add("tel");

        return DuplicateCandidateDto.builder()
                .id((long) (duplicatesCache.size() + 1))
                .clientId1(client1.get("id"))
                .clientId2(client2.get("id"))
                .clientName1(client1.get("nom"))
                .clientName2(client2.get("nom"))
                .similarityScore(similarity)
                .matchingFields(matchingFields)
                .clientType(clientType)
                .status("pending")
                .createdAt(LocalDateTime.now())
                .build();
    }

    private double calculateSimilarity(Map<String, String> client1, Map<String, String> client2) {
        int totalFields = 0;
        int matchingFields = 0;
        double totalScore = 0.0;

        String[] fieldsToCompare = {"nom", "pre", "nid", "dna", "tel", "email"};

        for (String field : fieldsToCompare) {
            String value1 = client1.get(field);
            String value2 = client2.get(field);

            if (value1 != null && value2 != null && !value1.isEmpty() && !value2.isEmpty()) {
                totalFields++;
                double fieldSimilarity = calculateStringSimilarity(value1, value2);
                totalScore += fieldSimilarity;

                if (fieldSimilarity >= 80.0) {
                    matchingFields++;
                }
            }
        }

        if (totalFields == 0) return 0.0;

        double avgSimilarity = totalScore / totalFields;
        double matchingBonus = (matchingFields * 10.0);

        return Math.min(100.0, avgSimilarity + matchingBonus);
    }

    private double calculateStringSimilarity(String str1, String str2) {
        if (str1 == null || str2 == null) return 0.0;
        if (str1.equals(str2)) return 100.0;

        int distance = levenshteinDistance(
                str1.toLowerCase().trim(),
                str2.toLowerCase().trim()
        );
        int maxLength = Math.max(str1.length(), str2.length());

        if (maxLength == 0) return 100.0;

        return ((double) (maxLength - distance) / maxLength) * 100.0;
    }

    private int levenshteinDistance(String s1, String s2) {
        int len1 = s1.length();
        int len2 = s2.length();

        int[][] dp = new int[len1 + 1][len2 + 1];

        for (int i = 0; i <= len1; i++) {
            dp[i][0] = i;
        }

        for (int j = 0; j <= len2; j++) {
            dp[0][j] = j;
        }

        for (int i = 1; i <= len1; i++) {
            for (int j = 1; j <= len2; j++) {
                int cost = (s1.charAt(i - 1) == s2.charAt(j - 1)) ? 0 : 1;
                dp[i][j] = Math.min(
                        Math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1),
                        dp[i - 1][j - 1] + cost
                );
            }
        }

        return dp[len1][len2];
    }

    private boolean isSimilar(String str1, String str2) {
        if (str1 == null || str2 == null) return false;
        return calculateStringSimilarity(str1, str2) >= 80.0;
    }

    private List<Map<String, String>> generateMockClients(String clientType, int count) {
        List<Map<String, String>> clients = new ArrayList<>();
        Random random = new Random();

        String[] firstNames = {"Jean", "Marie", "Pierre", "Sophie", "Ahmed", "Fatima", "Kouassi", "Aya"};
        String[] lastNames = {"Kouame", "Toure", "Diallo", "Bamba", "Kone", "Traore", "Yao", "Assani"};

        for (int i = 0; i < Math.min(count, 100); i++) {
            Map<String, String> client = new HashMap<>();
            client.put("id", "CLI" + String.format("%06d", i + 1));
            client.put("nom", lastNames[random.nextInt(lastNames.length)]);
            client.put("pre", firstNames[random.nextInt(firstNames.length)]);
            client.put("nid", "CI" + random.nextInt(1000000));
            client.put("dna", "1980-01-01");
            client.put("tel", "+225" + random.nextInt(100000000));
            client.put("email", "client" + (i + 1) + "@example.com");
            clients.add(client);
        }

        return clients;
    }
}
