      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_1-1
      *> rules: [2002-SR-8.3.1.2.2.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.2.1 SR1 (Numeric literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V99 VALUE .5.
       01 E PIC 9.99.
       01 F PIC -9.
       PROCEDURE DIVISION.
           MOVE A TO E
           DISPLAY E
           COMPUTE E = +1 - .25
           DISPLAY E
           COMPUTE F = -.5 * 2
           DISPLAY F
           MOVE 7 TO F
           DISPLAY F
           STOP RUN.
