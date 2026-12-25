      *>--- conformance-case
      *> id: pb1171-sort-merge-report-file
      *> rules: [SR-13.18.46.3-3, SR-13.4.5.3-9, SR-14.9.40.3-8,
      *>    2002-SR-14.8.36.2-8, 2014-SR-14.9.36.2-8,
      *>    1985-SR-XIII.3.3.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1171-sort-merge-report-file-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR8: file-name-3 shall be described in a file
      *> description entry that is not for a report file. The marked
      *> SORT statement gives the sorted records to a report file. The
      *> 1985 text says it of the REPORT clause (§1985:XIII.3.3.3 SR3):
      *> the Procedure Division refers to such a file only in a USE,
      *> CLOSE or OPEN statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1171N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1171N2.RPT".
           SELECT IN1 ASSIGN TO "PB1171N2.IN1".
           SELECT IN2 ASSIGN TO "PB1171N2.IN2".
           SELECT SW ASSIGN TO "PB1171N2.SW".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       FD IN1.
       01 IN1-REC PIC X(3).
       FD IN2.
       01 IN2-REC PIC X(3).
       SD SW.
       01 SW-REC.
          05 K1 PIC 9(3).
       REPORT SECTION.
       RD RPT PAGE LIMIT 60.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IN1
           MOVE "123" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
<<         SORT SW ASCENDING K1 USING IN1 GIVING RPF
           DISPLAY "DONE"
           STOP RUN.
