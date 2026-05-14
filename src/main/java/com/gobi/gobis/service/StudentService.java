package com.gobi.gobis.service;

import com.gobi.gobis.model.Student;
import com.gobi.gobis.repository.StudentRepository;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

@Service
public class StudentService {

    @Autowired
    private StudentRepository studentRepository;

    public void saveStudentsFromExcel(MultipartFile file) throws IOException {
        List<Student> students = new ArrayList<>();
        Workbook workbook = new XSSFWorkbook(file.getInputStream());
        FormulaEvaluator evaluator = workbook.getCreationHelper().createFormulaEvaluator();
        Sheet sheet = workbook.getSheetAt(0);

        for (int i = 0; i <= sheet.getLastRowNum(); i++) {
            Row row = sheet.getRow(i);
            if (row == null) continue;

            Cell cellC = row.getCell(2); // Column C
            if (cellC == null) continue;

            String cellValue = getCellValueAsString(cellC, evaluator);
            if (cellValue == null || cellValue.isEmpty() || cellValue.equalsIgnoreCase("Mobile number")) {
                continue; 
            }

            try {
                Student student = new Student();
                student.setMobileNumber(cellValue);

                Cell cellD = row.getCell(3); // Column D (count)
                if (cellD != null) {
                    CellValue cellValueD = evaluator.evaluate(cellD);
                    if (cellValueD != null) {
                        if (cellValueD.getCellType() == CellType.NUMERIC) {
                            student.setCount((int) cellValueD.getNumberValue());
                        } else if (cellValueD.getCellType() == CellType.STRING) {
                            student.setCount(Integer.parseInt(cellValueD.getStringValue()));
                        }
                    }
                }
                students.add(student);
            } catch (Exception e) {
                System.err.println("Error parsing row " + i + ": " + e.getMessage());
            }
        }

        studentRepository.saveAll(students);
        workbook.close();
    }

    public List<Student> getAllStudents() {
        return studentRepository.findAll();
    }

    private String getCellValueAsString(Cell cell, FormulaEvaluator evaluator) {
        if (cell == null) return null;
        
        // Evaluate formula if present
        CellValue cellValue = evaluator.evaluate(cell);
        if (cellValue == null) return "";

        switch (cellValue.getCellType()) {
            case STRING:
                return cellValue.getStringValue();
            case NUMERIC:
                // Format to avoid scientific notation (e.g. 6.2E10 -> 6200000000)
                return String.format("%.0f", cellValue.getNumberValue());
            case BOOLEAN:
                return String.valueOf(cellValue.getBooleanValue());
            default:
                return "";
        }
    }
}
