      *>--- conformance-case
      *> id: g2mov04_literal_to_strong_group-control
      *> rules: [2002-SR-14.8.24.2-2, 2014-SR-14.9.24.2-2,
      *>    SR-14.9.25.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> g2mov04_literal_to_strong_group:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV04-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TS TYPEDEF STRONG.
          05 TA PIC X(3).
          05 TB PIC 9(2).
       01 SG TYPE TS.
       01 SH TYPE TS.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "XYZ" TO TA OF SH.
           MOVE 34 TO TB OF SH.
           MOVE SH TO SG.
           DISPLAY "OK"
           STOP RUN.
