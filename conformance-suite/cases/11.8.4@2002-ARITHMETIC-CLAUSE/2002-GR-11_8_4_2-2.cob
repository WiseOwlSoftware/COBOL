      *>--- conformance-case
      *> id: 2002-GR-11_8_4_2-2
      *> rules: [2002-GR-11.8.4.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.4.2 GR2 (ARITHMETIC clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDARITH.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X       PIC 9V99.
       01  X-ED    PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE X = 1 / 3 * 3
           MOVE X TO X-ED
           DISPLAY X-ED
           STOP RUN.
