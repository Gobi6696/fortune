package com.gobi.gobis.model;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Table(name = "mall_students")
@Data
public class Student {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String mobileNumber;
    private Integer count;
}
