package com.gobi.gobis.service;

import com.gobi.gobis.model.*;
import com.gobi.gobis.repository.*;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@Service
public class StoresService {

    @Autowired private DailyReportRepository dailyReportRepository;
    @Autowired private StoreRequestRepository storeRequestRepository;
    @Autowired private GRNRepository grnRepository;
    @Autowired private IndentRepository indentRepository;

    public void processStoresExcel(MultipartFile file) throws IOException {
        Workbook workbook = new XSSFWorkbook(file.getInputStream());
        FormulaEvaluator evaluator = workbook.getCreationHelper().createFormulaEvaluator();

        for (int i = 0; i < workbook.getNumberOfSheets(); i++) {
            Sheet sheet = workbook.getSheetAt(i);
            String name = sheet.getSheetName().toLowerCase();

            if (name.contains("daily report")) {
                parseDailyReport(sheet, evaluator);
            } else if (name.contains("request")) {
                parseRequest(sheet, evaluator);
            } else if (name.contains("grn")) {
                parseGRN(sheet, evaluator);
            } else if (name.contains("indent")) {
                parseIndent(sheet, evaluator);
            }
        }
        workbook.close();
    }

    private void parseDailyReport(Sheet sheet, FormulaEvaluator evaluator) {
        List<DailyReport> reports = new ArrayList<>();
        // Data starts after header row
        for (int i = 2; i <= sheet.getLastRowNum(); i++) {
            Row row = sheet.getRow(i);
            if (row == null || getVal(row, 0, evaluator).isEmpty()) continue;
            DailyReport report = new DailyReport();
            report.setDate(getVal(row, 0, evaluator));
            report.setOpeningStockOp(getVal(row, 1, evaluator));
            report.setPurchasesOp(getVal(row, 2, evaluator));
            report.setIssuesOp(getVal(row, 3, evaluator));
            report.setReturnsOp(getVal(row, 4, evaluator));
            report.setClosingStockOp(getVal(row, 5, evaluator));
            report.setStockVarianceOp(getVal(row, 6, evaluator));
            report.setOpeningStockProj(getVal(row, 7, evaluator));
            report.setPurchasesProj(getVal(row, 8, evaluator));
            report.setIssuesProj(getVal(row, 9, evaluator));
            report.setReturnsProj(getVal(row, 10, evaluator));
            report.setClosingStockProj(getVal(row, 11, evaluator));
            report.setStockVarianceProj(getVal(row, 12, evaluator));
            report.setRequestsReceived(getVal(row, 13, evaluator));
            report.setRequestsIssued(getVal(row, 14, evaluator));
            report.setRequestsCancelled(getVal(row, 15, evaluator));
            report.setRequestsPending(getVal(row, 16, evaluator));
            report.setIndentRaised(getVal(row, 17, evaluator));
            report.setIndentReceived(getVal(row, 18, evaluator));
            report.setIndentCancelled(getVal(row, 19, evaluator));
            report.setIndentPending(getVal(row, 20, evaluator));
            reports.add(report);
        }
        dailyReportRepository.saveAll(reports);
    }

    private void parseRequest(Sheet sheet, FormulaEvaluator evaluator) {
        List<StoreRequest> requests = new ArrayList<>();
        for (int i = 2; i <= sheet.getLastRowNum(); i++) {
            Row row = sheet.getRow(i);
            if (row == null || getVal(row, 1, evaluator).isEmpty()) continue;
            StoreRequest req = new StoreRequest();
            req.setRequestDate(getVal(row, 0, evaluator));
            req.setRequestNo(getVal(row, 1, evaluator));
            req.setDepartment(getVal(row, 2, evaluator));
            req.setItemCode(getVal(row, 3, evaluator));
            req.setItemName(getVal(row, 4, evaluator));
            req.setQtyRequested(parseDbl(getVal(row, 5, evaluator)));
            req.setQtyIssued(parseDbl(getVal(row, 6, evaluator)));
            req.setValue(parseDbl(getVal(row, 7, evaluator)));
            req.setDcNo(getVal(row, 8, evaluator));
            req.setIssuedDate(getVal(row, 9, evaluator));
            req.setIssuedBy(getVal(row, 10, evaluator));
            req.setReceivedBy(getVal(row, 11, evaluator));
            req.setRemarks(getVal(row, 12, evaluator));
            requests.add(req);
        }
        storeRequestRepository.saveAll(requests);
    }

    private void parseGRN(Sheet sheet, FormulaEvaluator evaluator) {
        List<GRN> grns = new ArrayList<>();
        for (int i = 4; i <= sheet.getLastRowNum(); i++) {
            Row row = sheet.getRow(i);
            if (row == null || getVal(row, 0, evaluator).isEmpty()) continue;
            GRN grn = new GRN();
            grn.setGateEntryNo(getVal(row, 0, evaluator));
            grn.setDate(getVal(row, 1, evaluator));
            grn.setVendor(getVal(row, 2, evaluator));
            grn.setPoNo(getVal(row, 3, evaluator));
            grn.setItemName(getVal(row, 4, evaluator));
            grn.setQtyReceived(getVal(row, 5, evaluator));
            grn.setQtyAccepted(getVal(row, 6, evaluator));
            grn.setQtyRejected(getVal(row, 7, evaluator));
            grn.setGrnNo(getVal(row, 8, evaluator));
            grn.setStoreLocation(getVal(row, 9, evaluator));
            grn.setVerifiedBy(getVal(row, 10, evaluator));
            grn.setRemarks(getVal(row, 11, evaluator));
            grns.add(grn);
        }
        grnRepository.saveAll(grns);
    }

    private void parseIndent(Sheet sheet, FormulaEvaluator evaluator) {
        List<Indent> indents = new ArrayList<>();
        for (int i = 2; i <= sheet.getLastRowNum(); i++) {
            Row row = sheet.getRow(i);
            if (row == null || getVal(row, 0, evaluator).isEmpty()) continue;
            Indent indent = new Indent();
            indent.setIndentNo(getVal(row, 0, evaluator));
            indent.setIndentDate(getVal(row, 1, evaluator));
            indent.setDepartment(getVal(row, 2, evaluator));
            indent.setItemName(getVal(row, 3, evaluator));
            indent.setQty(getVal(row, 4, evaluator));
            indent.setPoDate(getVal(row, 5, evaluator));
            indent.setPoNo(getVal(row, 6, evaluator));
            indent.setVendorName(getVal(row, 7, evaluator));
            indent.setDeptRequestedDate(getVal(row, 8, evaluator));
            indent.setActualReceiptDate(getVal(row, 9, evaluator));
            indent.setStatus(getVal(row, 10, evaluator));
            indent.setRemarks(getVal(row, 11, evaluator));
            indents.add(indent);
        }
        indentRepository.saveAll(indents);
    }

    private String getVal(Row row, int colIndex, FormulaEvaluator evaluator) {
        Cell cell = row.getCell(colIndex);
        if (cell == null) return "";
        CellValue cellValue = evaluator.evaluate(cell);
        if (cellValue == null) return "";
        switch (cellValue.getCellType()) {
            case STRING: return cellValue.getStringValue();
            case NUMERIC: return String.format("%.0f", cellValue.getNumberValue());
            case BOOLEAN: return String.valueOf(cellValue.getBooleanValue());
            default: return "";
        }
    }

    private Double parseDbl(String val) {
        try { return Double.parseDouble(val); } catch (Exception e) { return 0.0; }
    }

    public List<DailyReport> getDailyReports() { return dailyReportRepository.findAll(); }
    public List<StoreRequest> getStoreRequests() { return storeRequestRepository.findAll(); }
    public List<GRN> getGRNs() { return grnRepository.findAll(); }
    public List<Indent> getIndents() { return indentRepository.findAll(); }
}
