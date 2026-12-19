      *>--- conformance-case
      *> id: SR-14_9_16_3-1
      *> rules: [SR-14.9.16.3-1]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.16.3 SR1 (GENERATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: "The sum counter is signed, whether or not
      *> the corresponding PICTURE clause has an operational sign"
      *> (§2023:13.18.54.4 GR1), and the form a signed item takes on the
      *> device is the implementor's (§2023:14.9.11.4 GR1): the total is
      *> moved to an unsigned item before it is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "GENRPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 0.
       01  WS-TOT PIC 9(4).
       01  WS-TOT-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT1
           CONTROL IS FINAL.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC ZZ9 SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05 TOT COLUMN 1 PIC 9(4) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT1
           MOVE 5 TO WS-AMT
           GENERATE DET-LINE IN RPT1
           MOVE 7 TO WS-AMT
           GENERATE DET-LINE OF RPT1
           MOVE TOT TO WS-TOT
           MOVE WS-TOT TO WS-TOT-E
           DISPLAY WS-TOT-E
           TERMINATE RPT1
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
