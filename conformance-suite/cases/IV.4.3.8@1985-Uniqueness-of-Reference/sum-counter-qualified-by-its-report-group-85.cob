      *>--- conformance-case
      *> id: sum-counter-qualified-by-its-report-group-85
      *> rules: [1985-SR-IV.4.3.8.1-4, 1985-SR-XIII.3.9.3-5,
      *>    1985-SR-IV.4.3.8.1-L2.3]
      *> accept: [85]
      *> source-format: fixed
      *> requires: [A.4.11]
      *>---
      *> §1985:IV.4.3.8.1 SR3 lets a reference "be made unique by
      *> mentioning one or more of the higher level names in the
      *> hierarchy". Format 6 of the qualification formats qualifies
      *> data-name-3 by data-name-4, a report group, and that by
      *> report-name-2.
      *> Two reports each have a report group CF-1 with a sum counter
      *> TOT, so neither TOT nor TOT OF CF-1 is unique; the report-name
      *> after the group makes it so. Statements of the Procedure
      *> Division may alter a sum counter: 12 and 7 are moved to the
      *> two and shown again. A compiler that takes both references for
      *> one counter shows equal numbers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-RPT ASSIGN TO "SUMQUAL.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  F-RPT REPORTS ARE RPT-A RPT-B.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE ZERO.
       01  WS-SHOW PIC ZZ9.
       REPORT SECTION.
       RD  RPT-A CONTROL IS FINAL.
       01  CF-1 TYPE CONTROL FOOTING FINAL.
           05  LINE PLUS 1.
               10  TOT COLUMN 1 PIC 9(3) SUM WS-AMT.
       RD  RPT-B CONTROL IS FINAL.
       01  CF-1 TYPE CONTROL FOOTING FINAL.
           05  LINE PLUS 1.
               10  TOT COLUMN 1 PIC 9(3) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F-RPT.
           INITIATE RPT-A RPT-B.
           MOVE 12 TO TOT IN CF-1 OF RPT-A.
           MOVE 7 TO TOT OF CF-1 IN RPT-B.
           MOVE TOT OF CF-1 OF RPT-A TO WS-SHOW.
           DISPLAY "RPT-A [" WS-SHOW "]".
           MOVE TOT IN CF-1 IN RPT-B TO WS-SHOW.
           DISPLAY "RPT-B [" WS-SHOW "]".
           TERMINATE RPT-A RPT-B.
           CLOSE F-RPT.
           STOP RUN.
