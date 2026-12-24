      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-3-6
      *> rules: [2014-SR-13.18.63.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.63.2 SR3 (VALUE clause). A refusal: the rule
      *> forbids the signed literal on the unsigned report group
      *> item, and WiseOwl refuses it at 2014 with COBOL1625 there; a
      *> compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWVAL.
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
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC 9 VALUE -5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETAIL-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
