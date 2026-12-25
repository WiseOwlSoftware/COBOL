      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-9
      *> rules: [1985-SR-XV.3.2.3-9]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XV_3_2_3-9-ok
      *> requires: [A.4.11, use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR9: identifier-1 shall not reference a data
      *> item of the report section except a sum counter. DET-AMT is a
      *> printable item. The control names the sum counter. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGRPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DBGRPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DL TYPE DE LINE PLUS 1.
           05  DET-AMT COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  TYPE CF FINAL LINE PLUS 1.
           05  SC-TOT COLUMN 1 PIC 9(3) SUM WS-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
<<         USE FOR DEBUGGING ON DET-AMT.
       D1-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
