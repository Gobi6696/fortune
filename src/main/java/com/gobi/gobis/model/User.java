package com.gobi.gobis.model;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Table(name = "users")
@Data
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String fullName;
    private String username;

    @Column(unique = true)
    private String email;

    private String phone;
    private String password;
    private String role;
    private String company;
}
