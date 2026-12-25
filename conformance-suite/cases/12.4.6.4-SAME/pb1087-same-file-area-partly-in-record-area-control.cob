*>--- conformance-case
*> id: pb1087-same-file-area-partly-in-record-area-control
*> rules: [SR-12.4.6.4.3-9, 2014-SR-12.4.6.2-9, 2002-SR-12.3.6.2-9]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of pb1087-same-file-area-partly-in-record-area:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N10K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N101.dat".
           SELECT F2 ASSIGN TO "PB1087N102.dat".
           SELECT F3 ASSIGN TO "PB1087N103.dat".
           SELECT S1 ASSIGN TO "PB1087N10s.dat".
           SELECT R1 ASSIGN TO "PB1087N10r.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           SAME RECORD AREA FOR F1 F2 F3.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
