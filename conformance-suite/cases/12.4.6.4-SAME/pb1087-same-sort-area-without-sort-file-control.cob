*>--- conformance-case
*> id: pb1087-same-sort-area-without-sort-file-control
*> rules: [SR-12.4.6.4.3-8, 2014-SR-12.4.6.2-8, 2002-SR-12.3.6.2-8]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of pb1087-same-sort-area-without-sort-file:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N9K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N91.dat".
           SELECT F2 ASSIGN TO "PB1087N92.dat".
           SELECT F3 ASSIGN TO "PB1087N93.dat".
           SELECT S1 ASSIGN TO "PB1087N9s.dat".
           SELECT R1 ASSIGN TO "PB1087N9r.dat".
       I-O-CONTROL.
           SAME SORT AREA FOR S1 F2.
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
