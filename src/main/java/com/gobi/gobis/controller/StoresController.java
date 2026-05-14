package com.gobi.gobis.controller;

import com.gobi.gobis.model.*;
import com.gobi.gobis.service.StoresService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/stores")
@CrossOrigin(origins = "*", allowedHeaders = "*", methods = {RequestMethod.GET, RequestMethod.POST, RequestMethod.PUT, RequestMethod.DELETE, RequestMethod.OPTIONS})
public class StoresController {

    @Autowired private StoresService storesService;

    @PostMapping("/upload")
    public ResponseEntity<String> uploadExcel(@RequestParam("file") MultipartFile file) {
        try {
            storesService.processStoresExcel(file);
            return ResponseEntity.ok("Stores data processed successfully!");
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Failed to process stores data: " + e.getMessage());
        }
    }

    @GetMapping("/all")
    public ResponseEntity<Map<String, List<?>>> getAllData() {
        Map<String, List<?>> data = new HashMap<>();
        data.put("dailyReports", storesService.getDailyReports());
        data.put("requests", storesService.getStoreRequests());
        data.put("grns", storesService.getGRNs());
        data.put("indents", storesService.getIndents());
        return ResponseEntity.ok(data);
    }
}
