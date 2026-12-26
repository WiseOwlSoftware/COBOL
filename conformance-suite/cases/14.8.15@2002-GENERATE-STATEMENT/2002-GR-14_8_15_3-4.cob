      *>--- conformance-case
      *> id: 2002-GR-14_8_15_3-4
      *> rules: [GR-14.9.16.4-4, 2002-GR-14.8.15.3-4,
      *>     2014-GR-14.9.15.3-4, GR-13.8.6.3-p1, 2014-GR-13.8.5.2-p1,
      *>    2002-GR-13.7.5.2-p1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.16.4 GR4 is the same rule in 2023. Fails if a group
      *> of the first GENERATE is missing, is printed again by the
      *> second, or comes in another order.
      *> §2002:14.8.15.3 GR4 (GENERATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "GENRPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL
           PAGE LIMIT IS 20 LINES HEADING IS 1
           FIRST DETAIL IS 4 LAST DETAIL IS 18.
       01  RH-G TYPE IS REPORT HEADING LINE NUMBER IS 1.
           05 COLUMN 1 PIC X(3) VALUE "RH-".
       01  PH-G TYPE IS PAGE HEADING LINE NUMBER IS 2.
           05 COLUMN 1 PIC X(3) VALUE "PH-".
       01  CH-G TYPE IS CONTROL HEADING FINAL LINE NUMBER IS 4.
           05 COLUMN 1 PIC X(3) VALUE "CH-".
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(2) VALUE "DE".
           05 COLUMN 3 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-RH SECTION.
           USE BEFORE REPORTING RH-G.
       D-RH-P.
           DISPLAY "RH".
       D-PH SECTION.
           USE BEFORE REPORTING PH-G.
       D-PH-P.
           DISPLAY "PH".
       D-CH SECTION.
           USE BEFORE REPORTING CH-G.
       D-CH-P.
           DISPLAY "CH".
       D-DL SECTION.
           USE BEFORE REPORTING DL.
       D-DL-P.
           MOVE WS-N TO WS-N-E
           DISPLAY "DE" WS-N-E.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 1 TO WS-N
           GENERATE DL
           MOVE 2 TO WS-N
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
