      *>--- conformance-case
      *> id: 2014-GR-13_18_40_3-18
      *> rules: [2014-GR-13.18.40.3-18]
      *> accept: [2014]
      *> requires: [2014-A.4.8, 2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.3 GR18 (PICTURE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PG18.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC $9 LOCALE IS US SIZE IS 2.
       01 MX REDEFINES M PIC X(2).
       01 ST1 PIC X VALUE SPACE
          VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT FOR M.
       PROCEDURE DIVISION.
           MOVE "1$" TO MX
           VALIDATE M
           DISPLAY "[" ST1 "]"
           MOVE 1 TO M
           VALIDATE M
           DISPLAY "[" ST1 "]"
           STOP RUN.
