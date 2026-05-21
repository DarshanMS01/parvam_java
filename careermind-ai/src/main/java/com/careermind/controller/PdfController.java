package com.careermind.controller;

import com.careermind.service.PdfService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class PdfController {

    @Autowired
    private PdfService pdfService;

    @GetMapping("/notes/dsa-guide.pdf")
    public ResponseEntity<byte[]> getDsaNotes() {
        byte[] pdfBytes = pdfService.generateDsaGuide();
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=dsa-guide.pdf")
                .contentType(MediaType.APPLICATION_PDF)
                .body(pdfBytes);
    }

    @GetMapping("/notes/system-design.pdf")
    public ResponseEntity<byte[]> getSystemDesignNotes() {
        byte[] pdfBytes = pdfService.generateSystemDesignGuide();
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=system-design.pdf")
                .contentType(MediaType.APPLICATION_PDF)
                .body(pdfBytes);
    }

    @GetMapping("/notes/ai-basics.pdf")
    public ResponseEntity<byte[]> getAiNotes() {
        byte[] pdfBytes = pdfService.generateAiGuide();
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=ai-basics.pdf")
                .contentType(MediaType.APPLICATION_PDF)
                .body(pdfBytes);
    }

    @GetMapping("/notes/aptitude.pdf")
    public ResponseEntity<byte[]> getAptitudeNotes() {
        byte[] pdfBytes = pdfService.generateAptitudeGuide();
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=aptitude.pdf")
                .contentType(MediaType.APPLICATION_PDF)
                .body(pdfBytes);
    }

    @GetMapping("/notes/soft-skills.pdf")
    public ResponseEntity<byte[]> getSoftSkillsNotes() {
        byte[] pdfBytes = pdfService.generateSoftSkillsGuide();
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=soft-skills.pdf")
                .contentType(MediaType.APPLICATION_PDF)
                .body(pdfBytes);
    }
}
