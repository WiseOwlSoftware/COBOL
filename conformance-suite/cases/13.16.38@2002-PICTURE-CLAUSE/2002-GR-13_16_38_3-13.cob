      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-13
      *> rules: [2002-GR-13.16.38.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR13 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRULE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9PP.
       01 Y PIC 999.
       01 E1 PIC **9.
       01 E2 PIC 99B99.
       01  Y-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 500 TO X
           MOVE X TO Y
           MOVE Y TO Y-E
           DISPLAY Y-E
           MOVE 5 TO E1
           DISPLAY E1
           MOVE 1234 TO E2
           DISPLAY E2
           STOP RUN.
