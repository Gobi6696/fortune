package com.gobi.gobis.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/dashboard")
@CrossOrigin(origins = "*")
public class DashboardController {

    @GetMapping("/stats")
    public ResponseEntity<?> getStats() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("revenue", 42500);
        stats.put("activeOrders", 156);
        stats.put("inventoryCount", 1240);
        stats.put("pendingInvoices", 24);
        stats.put("revenueTrend", "+12.5%");
        
        return ResponseEntity.ok(stats);
    }
}
