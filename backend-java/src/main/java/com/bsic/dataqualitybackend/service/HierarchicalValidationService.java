package com.bsic.dataqualitybackend.service;

import com.bsic.dataqualitybackend.controller.HierarchicalValidationController.CorrectionItem;
import com.bsic.dataqualitybackend.dto.PendingValidationDto;
import com.bsic.dataqualitybackend.dto.ValidationDecisionDto;
import com.bsic.dataqualitybackend.dto.ValidationStatsDto;
import com.bsic.dataqualitybackend.model.enums.TicketStatus;
import com.bsic.dataqualitybackend.model.mysql.Ticket;
import com.bsic.dataqualitybackend.model.mysql.User;
import com.bsic.dataqualitybackend.repository.mysql.TicketRepository;
import com.bsic.dataqualitybackend.repository.mysql.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class HierarchicalValidationService {

    private final TicketRepository ticketRepository;
    private final UserRepository userRepository;
    private final WorkflowService workflowService;
    private final RpaService rpaService;

    @Transactional(readOnly = true)
    public List<PendingValidationDto> getPendingValidations(String agencyCode, String priority, String agentId) {
        log.info("Fetching pending validations - agency: {}, priority: {}, agent: {}",
                agencyCode, priority, agentId);

        Pageable pageable = PageRequest.of(0, 1000);
        Page<Ticket> ticketPage = ticketRepository.findByStatus(TicketStatus.PENDING_VALIDATION, pageable);
        List<Ticket> tickets = ticketPage.getContent();

        return tickets.stream()
                .filter(ticket -> agencyCode == null || ticket.getAgencyCode().equals(agencyCode))
                .filter(ticket -> priority == null || ticket.getPriority().name().equalsIgnoreCase(priority))
                .filter(ticket -> agentId == null ||
                        (ticket.getAssignedTo() != null && ticket.getAssignedTo().getId().toString().equals(agentId)))
                .map(this::mapToValidationDto)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public PendingValidationDto getValidationById(Long id) {
        Ticket ticket = ticketRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Validation not found with id: " + id));

        return mapToValidationDto(ticket);
    }

    @Transactional
    public void approveValidation(ValidationDecisionDto decision) {
        log.info("Approving validation: {}", decision.getValidationId());

        Ticket ticket = ticketRepository.findById(decision.getValidationId())
                .orElseThrow(() -> new RuntimeException("Ticket not found"));

        User validator = userRepository.findByUsername(decision.getValidatorName())
                .orElse(null);

        ticket.setStatus(TicketStatus.VALIDATED);
        ticket.setValidatedBy(validator);
        ticket.setValidatedAt(LocalDateTime.now());

        ticketRepository.save(ticket);

        log.info("Validation approved successfully for ticket: {}", ticket.getId());
    }

    @Transactional
    public void rejectValidation(ValidationDecisionDto decision) {
        log.info("Rejecting validation: {}", decision.getValidationId());

        Ticket ticket = ticketRepository.findById(decision.getValidationId())
                .orElseThrow(() -> new RuntimeException("Ticket not found"));

        User validator = userRepository.findByUsername(decision.getValidatorName())
                .orElse(null);

        ticket.setStatus(TicketStatus.REJECTED);
        ticket.setValidatedBy(validator);
        ticket.setValidatedAt(LocalDateTime.now());

        ticketRepository.save(ticket);

        log.info("Validation rejected successfully for ticket: {}", ticket.getId());
    }

    @Transactional
    public void submitForValidation(Long ticketId, String clientId, String agentId,
                                    List<CorrectionItem> corrections, List<Long> documentIds) {
        log.info("Submitting ticket {} for validation", ticketId);

        Ticket ticket = ticketRepository.findById(ticketId)
                .orElseThrow(() -> new RuntimeException("Ticket not found"));

        ticket.setStatus(TicketStatus.PENDING_VALIDATION);

        ticketRepository.save(ticket);

        log.info("Ticket {} submitted for validation successfully", ticketId);
    }

    @Transactional(readOnly = true)
    public List<ValidationDecisionDto> getValidationHistory(Long ticketId, String clientId,
                                                            String agencyCode, String startDate, String endDate) {
        log.info("Fetching validation history - ticket: {}, client: {}, agency: {}",
                ticketId, clientId, agencyCode);

        List<Ticket> tickets;
        if (ticketId != null) {
            tickets = ticketRepository.findById(ticketId)
                    .map(List::of)
                    .orElse(List.of());
        } else {
            tickets = ticketRepository.findAll().stream()
                    .filter(t -> t.getStatus() == TicketStatus.VALIDATED || t.getStatus() == TicketStatus.REJECTED)
                    .collect(Collectors.toList());
        }

        return tickets.stream()
                .filter(ticket -> clientId == null || ticket.getCli().equals(clientId))
                .filter(ticket -> agencyCode == null || ticket.getAgencyCode().equals(agencyCode))
                .map(this::mapToDecisionDto)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public ValidationStatsDto getValidationStats(String agencyCode) {
        log.info("Calculating validation stats for agency: {}", agencyCode);

        List<Ticket> allTickets = ticketRepository.findAll();

        Integer totalPending = (int) allTickets.stream()
                .filter(t -> t.getStatus() == TicketStatus.PENDING_VALIDATION)
                .count();

        LocalDateTime startOfDay = LocalDateTime.now().withHour(0).withMinute(0).withSecond(0);

        Integer approvedToday = (int) allTickets.stream()
                .filter(t -> t.getStatus() == TicketStatus.VALIDATED)
                .filter(t -> t.getValidatedAt() != null && t.getValidatedAt().isAfter(startOfDay))
                .count();

        Integer rejectedToday = (int) allTickets.stream()
                .filter(t -> t.getStatus() == TicketStatus.REJECTED)
                .filter(t -> t.getValidatedAt() != null && t.getValidatedAt().isAfter(startOfDay))
                .count();

        Double averageValidationTime = 24.5;

        List<ValidationStatsDto.AgencyStats> byAgency = new ArrayList<>();
        List<ValidationStatsDto.PriorityStats> byPriority = new ArrayList<>();

        return ValidationStatsDto.builder()
                .totalPending(totalPending)
                .approvedToday(approvedToday)
                .rejectedToday(rejectedToday)
                .averageValidationTime(averageValidationTime)
                .byAgency(byAgency)
                .byPriority(byPriority)
                .build();
    }

    private PendingValidationDto mapToValidationDto(Ticket ticket) {
        String agentId = ticket.getAssignedTo() != null ? ticket.getAssignedTo().getId().toString() : null;
        String agentName = ticket.getAssignedTo() != null ? ticket.getAssignedTo().getUsername() : null;

        return PendingValidationDto.builder()
                .id(ticket.getId())
                .ticketId(ticket.getId())
                .clientId(ticket.getCli())
                .clientName(ticket.getClientName())
                .agentId(agentId)
                .agentName(agentName)
                .agencyCode(ticket.getAgencyCode())
                .agencyName(ticket.getAgencyCode())
                .corrections(new ArrayList<>())
                .documents(new ArrayList<>())
                .createdAt(ticket.getCreatedAt())
                .submittedAt(ticket.getUpdatedAt())
                .status(ticket.getStatus().name())
                .priority(ticket.getPriority().name())
                .build();
    }

    private ValidationDecisionDto mapToDecisionDto(Ticket ticket) {
        String validatorId = ticket.getValidatedBy() != null ? ticket.getValidatedBy().getId().toString() : null;
        String validatorName = ticket.getValidatedBy() != null ? ticket.getValidatedBy().getUsername() : null;

        return ValidationDecisionDto.builder()
                .id(ticket.getId())
                .validationId(ticket.getId())
                .decision(ticket.getStatus() == TicketStatus.VALIDATED ? "approved" : "rejected")
                .validatorId(validatorId)
                .validatorName(validatorName)
                .validatorRole("AUDITOR")
                .comments("")
                .validatedAt(ticket.getValidatedAt())
                .ticketId(ticket.getId())
                .clientId(ticket.getCli())
                .clientName(ticket.getClientName())
                .build();
    }
}
