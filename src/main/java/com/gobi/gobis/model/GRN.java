package com.gobi.gobis.model;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Data
@Table(name = "store_grns")
public class GRN {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String gateEntryNo;
    private String date;
    private String vendor;
    private String poNo;
    private String itemName;
    private String qtyReceived;
    private String qtyAccepted;
    private String qtyRejected;
    private String grnNo;
    private String storeLocation;
    private String verifiedBy;
    private String remarks;
}
