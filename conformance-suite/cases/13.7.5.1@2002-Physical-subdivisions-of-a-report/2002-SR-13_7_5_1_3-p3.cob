      *>--- conformance-case
      *> id: 2002-SR-13_7_5_1_3-p3
      *> rules: [2002-SR-13.7.5.1.3-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.7.5.1.3 p3 (Physical subdivisions of a report). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: p3: "A report item referenced in a function
      *> identifier ... shall be an elementary report item". Fine as
      *> written, but WS-N is unedited numeric and is DISPLAYed; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTFN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5) VALUE "ABCDE".
       01  WS-NUM  PIC 999 VALUE 123.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS 1.
           05 R-NAME COLUMN 1 PIC X(5) SOURCE WS-NAME.
           05 R-NUM  COLUMN 10 PIC 999 SOURCE WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION LENGTH (R-NAME) = 5
               DISPLAY "NAME LENGTH 5"
           ELSE
               DISPLAY "NAME LENGTH WRONG"
           END-IF
           IF FUNCTION LENGTH (R-NUM) = 3
               DISPLAY "NUM LENGTH 3"
           ELSE
               DISPLAY "NUM LENGTH WRONG"
           END-IF
           STOP RUN.
