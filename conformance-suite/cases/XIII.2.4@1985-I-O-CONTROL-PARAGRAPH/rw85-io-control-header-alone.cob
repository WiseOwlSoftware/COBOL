      *>--- conformance-case
      *> id: rw85-io-control-header-alone
      *> rules: [1985-FMT-XIII.2.4.2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.4.2: all that follows the header of the
      *> I-O-CONTROL paragraph stands in one bracket, so the header
      *> may be written alone, in a program that writes a report.
      *> Fails if a clause or a second period is asked for after the
      *> header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWIOCHDR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "RWIOCHDR.RPT".
       I-O-CONTROL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES FIRST DETAIL 3.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "DETAIL ON LINE " WS-LC-E.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
