      *>--- conformance-case
      *> id: page-counter-in-a-sum-clause-85
      *> rules: [1985-SR-XIII.3.5.5-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: page_counter_in_a_source_clause_85
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.5.5 (2): "In the Report Section, a reference to
      *> PAGE-COUNTER can only appear in a SOURCE clause." That of
      *> the marked line is in a SUM clause.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCSUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PCSUM.RPT".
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
<<         05  COLUMN 1 PIC 9(4) SUM PAGE-COUNTER.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPF.
           INITIATE RPT.
           GENERATE D.
           TERMINATE RPT.
           CLOSE RPF.
           DISPLAY "DONE".
           STOP RUN.
