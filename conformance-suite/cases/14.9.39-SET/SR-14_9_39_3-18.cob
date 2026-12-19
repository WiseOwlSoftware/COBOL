      *>--- conformance-case
      *> id: SR-14_9_39_3-18
      *> rules: [SR-14.9.39.3-18]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR18 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETBASED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC-ITEM   PIC X(5) VALUE "HELLO".
       01 BASED-ITEM PIC X(5) BASED.
       PROCEDURE DIVISION.
           SET ADDRESS OF BASED-ITEM TO ADDRESS OF SRC-ITEM
           DISPLAY BASED-ITEM
           MOVE "WORLD" TO BASED-ITEM
           DISPLAY SRC-ITEM
           STOP RUN.
