      *>--- conformance-case
      *> id: SR-14_9_26_3-2
      *> rules: [SR-14.9.26.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.26.3 SR2 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULGIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A        PIC 9V9 VALUE 2.5.
       01  B        PIC 9   VALUE 3.
       01  E        PIC 9.99.
       01  F        PIC 999.
       01  F-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY A BY B GIVING E
           DISPLAY E
           MULTIPLY A BY B GIVING F
           MOVE F TO F-E
           DISPLAY F-E
           STOP RUN.
