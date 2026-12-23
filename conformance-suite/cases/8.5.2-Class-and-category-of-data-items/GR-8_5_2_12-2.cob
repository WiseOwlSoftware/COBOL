      *>--- conformance-case
      *> id: GR-8_5_2_12-2
      *> rules: [GR-8.5.2.12-2]
      *> accept: {from: 2023}
      *> requires: [A.3-16, A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.12 GR2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-SHORT USAGE BINARY-SHORT VALUE 123.
       01 B-CHAR  USAGE BINARY-CHAR VALUE -5.
       01 F-LONG  USAGE FLOAT-LONG.
       01 ED      PIC -(4)9.
       PROCEDURE DIVISION.
           ADD 7 TO B-SHORT
           MOVE B-SHORT TO ED
           DISPLAY ED
           MOVE B-CHAR TO ED
           DISPLAY ED
           MOVE 2.5 TO F-LONG
           COMPUTE F-LONG = F-LONG * 4
           MOVE F-LONG TO ED
           DISPLAY ED
           STOP RUN.
