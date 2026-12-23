      *>--- conformance-case
      *> id: pb6754-source-counter-of-other-report
      *> rules: [1985-SR-XIII.3.18.3-1, 2014-SR-13.18.53.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6754. §1985:XIII.3.18.3 SR1 admits a SOURCE operand that is a
      *> "Sum counter that is part of the report within which the SOURCE clause
      *> appears". R1 and R2 each define a sum counter SC ("The highest permissible
      *> qualifier of a sum counter is the report-name", §1985:XIII.3.19.3 SR5), and R1's
      *> SOURCE SC OF R2 names the OTHER report's counter: refused as COBOL2144
      *> (SR1), not as an unqualified-counter error (COBOL2145) the program is
      *> free of.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6754A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "pb6754a.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01 WS-A.
           05 WAMT PIC 99 VALUE 5.
           05 WBMT PIC 99 VALUE 7.
       REPORT SECTION.
       RD R1 CONTROL IS FINAL
           PAGE LIMIT 20 LINES.
       01 D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 99 SOURCE WAMT.
       01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 SC COLUMN 1 PIC 999 SUM WAMT.
           05 COLUMN 6 PIC 999 SOURCE SC OF R2.
       RD R2 CONTROL IS FINAL
           PAGE LIMIT 20 LINES.
       01 D2 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 99 SOURCE WBMT.
       01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 SC COLUMN 1 PIC 999 SUM WBMT.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPF.
           INITIATE R1 R2.
           GENERATE D1.
           GENERATE D2.
           GENERATE D2.
           TERMINATE R1 R2.
           CLOSE RPF.
           DISPLAY "DONE".
           STOP RUN.
