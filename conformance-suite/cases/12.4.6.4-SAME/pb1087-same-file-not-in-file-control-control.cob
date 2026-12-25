      *>--- conformance-case
      *> id: pb1087-same-file-not-in-file-control-control
      *> rules: [SR-12.4.6.4.3-2, 2014-SR-12.4.6.2-2,
      *>    2002-SR-12.3.6.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb1087-same-file-not-in-file-control:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N1K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N11.dat".
           SELECT F2 ASSIGN TO "PB1087N12.dat".
           SELECT F3 ASSIGN TO "PB1087N13.dat".
           SELECT S1 ASSIGN TO "PB1087N1s.dat".
           SELECT R1 ASSIGN TO "PB1087N1r.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2.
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
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.
