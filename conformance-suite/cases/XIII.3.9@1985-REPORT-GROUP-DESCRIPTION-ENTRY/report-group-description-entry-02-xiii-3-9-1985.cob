      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-XIII_3_9_3-6
      *> rules: [1985-SR-XIII.3.9.3-6]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.9.3 SR6 (THE REPORT GROUP DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 14 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2247 there; a compiler that
      *> accepts it fails. Placed from written and run by the 1985 draft
      *> triage (witnesses-85k): a draft that still mismatched in
      *> rerun-85g, corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSR6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL.
           05.
               10  LINE PLUS 1 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_9_3-7
      *> rules: [1985-SR-XIII.3.9.3-7]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.9.3 SR7 (THE REPORT GROUP DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 24 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL5092 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL PAGE LIMIT IS 60 LINES.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-AMT.
       01  TYPE IS CONTROL FOOTING FINAL.
           05  TOT-GRP LINE NUMBER IS PLUS 2.
               10  TOT-X COLUMN 1 PIC 9(5) SUM W-AMT.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           DISPLAY TOT-GRP.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_9_3-8
      *> rules: [1985-SR-XIII.3.9.3-8]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.9.3 SR8 (THE REPORT GROUP DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 18 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2247 there; a compiler that
      *> accepts it fails. Placed from written and run by the 1985
      *> audit's drafts pass (a draft that mismatched on an older build,
      *> re-run to MATCH with its expectation unchanged, witnesses-85g)
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWUSAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT LABEL RECORDS ARE OMITTED REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       01  WS-KEY PIC X VALUE "A".
       REPORT SECTION.
       RD  RPT CONTROLS ARE WS-KEY PAGE LIMIT IS 60 LINES.
       01  DTL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  TYPE CONTROL FOOTING WS-KEY LINE PLUS 1.
           05 TOT PIC 9(5) SUM WS-AMT USAGE DISPLAY.
           05 COLUMN 1 PIC 9(5) SOURCE TOT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE PRT.
           STOP RUN.
