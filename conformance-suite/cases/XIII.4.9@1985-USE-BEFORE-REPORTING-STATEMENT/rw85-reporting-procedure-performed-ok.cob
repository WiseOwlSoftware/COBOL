      *>--- conformance-case
      *> id: rw85-reporting-procedure-performed-ok
      *> rules: [1985-GR-XIII.4.9.4-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of rw85-go-to-a-reporting-procedure: the
      *> nondeclarative part refers to a procedure-name of a USE BEFORE
      *> REPORTING section with a PERFORM statement, which
      *> §1985:XIII.4.9.4 GR3 permits. The procedure runs before the
      *> detail and again at the PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RU00.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RU00.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE BEFORE REPORTING DE-1.
       D-1-P.
           DISPLAY "REPORTING PROCEDURE".
       END DECLARATIVES.
       M-1 SECTION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           DISPLAY "GENERATED".
           PERFORM D-1-P.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "CLOSED".
           STOP RUN.
