*>--- conformance-case
*> id: pb1226-constant-length-report-group-ok
*> rules: [2002-SR-13.9.2-11, 2014-SR-13.10.2-11, SR-13.10.3-11]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of pb1226-constant-length-report-group:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1226NKG-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1226NKG-C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES.
       01  DL TYPE DE LINE PLUS 1.
           03  EL COLUMN 1 PIC X(5) VALUE "ABCDE".
       01  KG CONSTANT AS LENGTH OF EL.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
