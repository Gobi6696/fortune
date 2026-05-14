package com.gobi.gobis.service;

import com.gobi.gobis.model.PublicData;
import com.gobi.gobis.repository.PublicDataRepository;
import org.apache.poi.ss.usermodel.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import lombok.extern.slf4j.Slf4j;

import com.monitorjbl.xlsx.StreamingReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;

@Service
@Slf4j
public class PublicDataService {

    @Autowired
    private PublicDataRepository publicDataRepository;

    @Transactional
    public void importPublicData(File file) throws Exception {
        log.info("Starting ultra-memory-efficient streaming import: {}", file.getAbsolutePath());
        
        try (Workbook workbook = StreamingReader.builder()
                     .rowCacheSize(100)
                     .bufferSize(4096)
                     .open(file)) {
             
            Sheet sheet = workbook.getSheetAt(0);

        List<PublicData> batchList = new ArrayList<>();
        int batchSize = 1000;

        for (Row row : sheet) {
            // Skip headers (Row 0)
            if (row.getRowNum() == 0) continue;
            
            if (getVal(row, 1).isEmpty()) continue;

            PublicData data = new PublicData();
            data.setName(getVal(row, 1));
            data.setGender(getVal(row, 2));
            data.setDob(getVal(row, 3));
            
            String ageStr = getVal(row, 4);
            if (!ageStr.isEmpty()) {
                try { data.setAge((int) Double.parseDouble(ageStr)); } catch (Exception e) {}
            }
            
            data.setAddress(getVal(row, 5));
            data.setCity(getVal(row, 6));
            data.setDistrict(getVal(row, 7));
            data.setPhone(getVal(row, 8));
            
            batchList.add(data);

            if (batchList.size() >= batchSize) {
                publicDataRepository.saveAll(batchList);
                log.info("Saved {} rows so far...", row.getRowNum());
                batchList.clear();
            }
        }
        
        if (!batchList.isEmpty()) {
            publicDataRepository.saveAll(batchList);
            log.info("Import completed successfully!");
        }
      }
    }

    public Page<PublicData> getAllData(Pageable pageable) {
        return publicDataRepository.findAll(pageable);
    }

    public Page<PublicData> searchData(String query, Pageable pageable) {
        return publicDataRepository.searchPublicData(query, pageable);
    }

    private String getVal(Row row, int colIndex) {
        Cell cell = row.getCell(colIndex);
        if (cell == null) return "";
        
        switch (cell.getCellType()) {
            case STRING: return cell.getStringCellValue();
            case NUMERIC: return String.format("%.0f", cell.getNumericCellValue());
            case BOOLEAN: return String.valueOf(cell.getBooleanCellValue());
            case FORMULA: return cell.getStringCellValue(); // Streaming reader returns evaluated value for formulas
            default: return "";
        }
    }
}
