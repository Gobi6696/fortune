package com.gobi.gobis.model;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Data
@Table(name = "erode_public_data")
public class PublicData {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(columnDefinition = "TEXT")
    private String name;

    @Column(columnDefinition = "TEXT")
    private String gender;

    @Column(columnDefinition = "TEXT")
    private String dob;

    private Integer age;
    
    @Column(columnDefinition = "TEXT")
    private String address;
    
    @Column(columnDefinition = "TEXT")
    private String city;

    @Column(columnDefinition = "TEXT")
    private String district;

    @Column(columnDefinition = "TEXT")
    private String phone;
}
