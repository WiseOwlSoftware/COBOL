      *>--- conformance-case
      *> id: call-85-using-report-section-item
      *> rules: [1985-SR-X.5.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: call-85-using-report-section-item-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.3 SR3: each USING operand shall be a data item of
      *> the file, working-storage, communication or linkage section, of
      *> level 01 or 77 or elementary. SC-TOT is elementary and a data
      *> item of the report section. The control passes WS-AMT, of
      *> working-storage. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALRS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "CALRS.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DL TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  TYPE CF FINAL LINE PLUS 1.
           02 SC-TOT COLUMN 1 PIC 9(3) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "NOTHERE" USING SC-TOT
               ON OVERFLOW DISPLAY "NONE".
           STOP RUN.
