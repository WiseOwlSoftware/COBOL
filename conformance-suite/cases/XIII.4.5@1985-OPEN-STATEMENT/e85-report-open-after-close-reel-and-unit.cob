      *>--- conformance-case
      *> id: e85-report-open-after-close-reel-and-unit
      *> rules: [1985-GR-XIII.4.5.4-4]
      *> accept: [85]
      *> requires: [A.3-28, A.3-34, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.5.4 GR4: "each subsequent OPEN statement
      *> execution for that same report file must be preceded by the
      *> execution of a CLOSE statement, without the REEL, UNIT, or
      *> LOCK phrase, for that file." F is closed with the REEL phrase
      *> and G with the UNIT phrase, so each is still open and the OPEN
      *> that follows has the status 41 (§1985:VII.1.3.5). A critical
      *> status leaves what follows the USE procedure to the
      *> implementor, so that of F goes on with G and that of G ends
      *> the run. A compiler that lets CLOSE REEL or CLOSE UNIT close
      *> the whole file opens it again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3ROC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3ROCF.DAT" FILE STATUS IS SF.
           SELECT G ASSIGN TO "A3ROCG.DAT" FILE STATUS IS SG.
       DATA DIVISION.
       FILE SECTION.
       FD  F REPORT IS RPTF.
       FD  G REPORT IS RPTG.
       WORKING-STORAGE SECTION.
       01  SF PIC XX.
       01  SG PIC XX.
       REPORT SECTION.
       RD  RPTF.
       01  DF TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02 COLUMN NUMBER IS 1 PIC X VALUE "F".
       RD  RPTG.
       01  DG TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02 COLUMN NUMBER IS 1 PIC X VALUE "G".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "AFTER CLOSE REEL " SF.
           OPEN OUTPUT G.
           CLOSE G UNIT.
           OPEN EXTEND G.
           DISPLAY "G OPENED AGAIN".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       D2-P.
           DISPLAY "AFTER CLOSE UNIT " SG.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT F.
           CLOSE F REEL.
           OPEN EXTEND F.
           DISPLAY "F OPENED AGAIN".
           STOP RUN.
