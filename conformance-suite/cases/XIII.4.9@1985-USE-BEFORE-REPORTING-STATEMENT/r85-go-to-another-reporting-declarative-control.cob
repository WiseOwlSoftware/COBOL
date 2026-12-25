      *>--- conformance-case
      *> id: r85-go-to-another-reporting-declarative-control
      *> rules: [1985-GR-XIII.4.9.4-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of r85-go-to-another-reporting-declarative: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H18C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       01  DE-2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING DE-1.
       D1-P.
           DISPLAY "PROCEDURE OF DE-1".
       D2 SECTION.
           USE BEFORE REPORTING DE-2.
       D2-P.
           DISPLAY "PROCEDURE OF DE-2".
           PERFORM D1-P.
       END DECLARATIVES.
       MAIN-S SECTION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-2.
           DISPLAY "RETURNED".
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
