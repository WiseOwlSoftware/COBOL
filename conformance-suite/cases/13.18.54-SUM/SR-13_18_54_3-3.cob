      *>--- conformance-case
      *> id: SR-13_18_54_3-3
      *> rules: [SR-13.18.54.3-3, 2014-FMT-13.18.54.1,
      *>    2014-SR-13.18.54.2-3, 2014-SR-13.18.54.2-2,
      *>    2014-FMT-13.14.1]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR3 (SUM clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.54.4 GR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: Legal form (ROUNDED with COLUMN). Whether
      *> the SUM clause rounding applies to each addition into a
      *> one-digit counter is not clear from GR3/GR4 (GR4 speaks of
      *> ROUNDED in the SOURCE clause), so 2.7 -> 3 is not certain; use
      *> an addend whose sum needs no rounding. (§2023:13.18.54.4 GR5)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMRND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  WS-VAL PIC 9V9 VALUE 2.0.
       01  WS-OUT PIC 9.
       01  WS-OUT-E PIC X.
       REPORT SECTION.
       RD  RPT1 CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9.9 SOURCE WS-VAL.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 TOT COLUMN 1 PIC 9 SUM WS-VAL ROUNDED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT1
           GENERATE DET
           MOVE TOT TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           TERMINATE RPT1
           CLOSE RPT-FILE
           STOP RUN.
