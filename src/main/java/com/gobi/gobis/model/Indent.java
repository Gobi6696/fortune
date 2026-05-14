package com.gobi.gobis.model;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Data
@Table(name = "store_indents")
public class Indent {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String indentNo;
    private String indentDate;
    private String department;
    private String itemName;
    private String qty;
    private String poDate;
    private String poNo;
    private String vendorName;
    private String deptRequestedDate;
    private String actualReceiptDate;
    private String status;
    private String remarks;
}
