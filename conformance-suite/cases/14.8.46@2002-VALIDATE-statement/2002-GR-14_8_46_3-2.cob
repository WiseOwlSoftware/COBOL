      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-2
      *> rules: [2002-GR-14.8.46.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.46.3 GR2 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 NUM-FLD PIC 999 VALUE 42.
          05 IX-FLD USAGE INDEX.
       PROCEDURE DIVISION.
           SET IX-FLD TO 1
           VALIDATE REC
           DISPLAY NUM-FLD
           DISPLAY "VALIDATE DONE"
           STOP RUN.
