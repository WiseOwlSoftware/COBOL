      *>--- conformance-case
      *> id: 2002-SR-13_16_43_2-7
      *> rules: [2002-SR-13.16.43.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR7 (RENAMES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X(3) VALUE "ABC".
          05 B PIC X(2) VALUE "DE".
          05 C PIC 9(3) VALUE 123.
       66 AB RENAMES A THRU B.
       66 BC RENAMES B THROUGH C.
       66 CC RENAMES C.
       01  CC-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY AB
           DISPLAY BC
           MOVE CC TO CC-E
           DISPLAY CC-E
           MOVE "XY" TO B
           DISPLAY AB
           DISPLAY BC
           STOP RUN.
