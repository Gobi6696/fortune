package com.gobi.gobis.controller;

import com.gobi.gobis.model.PublicData;
import com.gobi.gobis.service.PublicDataService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("/api/public-data")
@CrossOrigin(origins = "*", allowedHeaders = "*", methods = {RequestMethod.GET, RequestMethod.POST, RequestMethod.PUT, RequestMethod.DELETE, RequestMethod.OPTIONS})
public class PublicDataController {

    @Autowired
    private PublicDataService publicDataService;

    @PostMapping("/upload")
    public ResponseEntity<String> uploadExcel(@RequestParam("file") MultipartFile file) {
        java.io.File tempFile = null;
        try {
            tempFile = java.io.File.createTempFile("upload-", ".xlsx");
            // More reliable way to save the file
            java.nio.file.Files.copy(file.getInputStream(), tempFile.toPath(), java.nio.file.StandardCopyOption.REPLACE_EXISTING);
            
            publicDataService.importPublicData(tempFile);
            return ResponseEntity.ok("Public data imported successfully!");
        } catch (Exception e) {
            e.printStackTrace();
            // Return the full error name so we know exactly what is wrong
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Server Error (" + e.getClass().getSimpleName() + "): " + e.getMessage());
        } finally {
            if (tempFile != null && tempFile.exists()) {
                tempFile.delete();
            }
        }
    }

    @GetMapping
    public ResponseEntity<Page<PublicData>> getAllData(
            @RequestParam(required = false) String search,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "200") int size) {
        
        Pageable pageable = PageRequest.of(page, size);
        if (search != null && !search.isEmpty()) {
            return ResponseEntity.ok(publicDataService.searchData(search, pageable));
        }
        return ResponseEntity.ok(publicDataService.getAllData(pageable));
    }
}
