      *>--- conformance-case
      *> id: address-of-report-section-item-control
      *> rules: [2002-SR-8.4.2.11.2-1, SR-8.4.3.11.3-1,
      *>    2014-SR-8.4.2.11.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> address-of-report-section-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRRPT-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "adrrpt.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 W PIC X.
       REPORT SECTION.
       RD R1.
       01 D1 TYPE DETAIL LINE PLUS 1.
          05 F1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF W
           DISPLAY "OK"
           STOP RUN.
