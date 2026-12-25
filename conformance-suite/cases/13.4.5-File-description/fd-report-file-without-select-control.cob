      *>--- conformance-case
      *> id: fd-report-file-without-select-control
      *> rules: [SR-13.4.5.3-1, 2014-SR-13.4.4.2-1,
      *>    2002-SR-13.3.4.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of fd-report-file-without-select: F9 has a file
      *> control entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16FRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "A16FRC1.DAT".
           SELECT F9 ASSIGN TO "A16FRC9.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       FD  F9 REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
