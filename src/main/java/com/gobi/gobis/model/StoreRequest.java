package com.gobi.gobis.model;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Data
@Table(name = "store_requests")
public class StoreRequest {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String requestDate;
    private String requestNo;
    private String department;
    private String itemCode;
    private String itemName;
    private Double qtyRequested;
    private Double qtyIssued;
    private Double value;
    private String dcNo;
    private String issuedDate;
    private String issuedBy;
    private String receivedBy;
    private String remarks;
}
