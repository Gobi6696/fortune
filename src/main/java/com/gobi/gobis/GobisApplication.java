package com.gobi.gobis;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class GobisApplication {

    public static void main(String[] args) {
        SpringApplication.run(GobisApplication.class, args);

        System.out.println("hello everyone");
        System.out.print("hello everyone");
    }

}
