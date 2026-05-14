package com.gobi.gobis.model;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Data
@Table(name = "store_daily_reports")
public class DailyReport {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String date;
    private String openingStockOp;
    private String purchasesOp;
    private String issuesOp;
    private String returnsOp;
    private String closingStockOp;
    private String stockVarianceOp;
    private String openingStockProj;
    private String purchasesProj;
    private String issuesProj;
    private String returnsProj;
    private String closingStockProj;
    private String stockVarianceProj;
    private String requestsReceived;
    private String requestsIssued;
    private String requestsCancelled;
    private String requestsPending;
    private String indentRaised;
    private String indentReceived;
    private String indentCancelled;
    private String indentPending;
}
