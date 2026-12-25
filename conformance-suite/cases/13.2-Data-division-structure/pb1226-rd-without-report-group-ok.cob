*>--- conformance-case
*> id: pb1226-rd-without-report-group-ok
*> rules: [FMT-13.2.1, FMT-13.8.2, GR-13.8.1-p1, SR-13.8.4-p2,
*>    2014-FMT-13.2.1, 2014-SR-13.8.3-p2, 2014-GR-13.8-p1,
*>    2014-FMT-13.8.1,
*>    2002-SR-13.7.3-p2]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of pb1226-rd-without-report-group:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1226N1-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1226N1-C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
