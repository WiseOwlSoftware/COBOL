      *>--- conformance-case
      *> id: page_counter_in_a_source_clause_85
      *> rules: [1985-SR-XIII.3.5.5-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> Control of page-counter-in-a-sum-clause-85: PAGE-COUNTER is
      *> in a SOURCE clause alone (§1985:XIII.3.5.5 (2)), and the SUM
      *> clause names a data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCSUMC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PCSUMC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01  D TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE IS W.
           05  COLUMN 3 PIC 9 SOURCE IS PAGE-COUNTER.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05  COLUMN 1 PIC 9(4) SUM W.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPF.
           INITIATE RPT.
           GENERATE D.
           TERMINATE RPT.
           CLOSE RPF.
           DISPLAY "DONE".
           STOP RUN.
