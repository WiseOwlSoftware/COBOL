      *>--- conformance-case
      *> id: GR-14_9_39_4-13
      *> rules: [GR-14.9.39.4-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.4 GR13 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETBASED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A        PIC X(5) VALUE "HELLO".
       01  W-B        PIC X(5) VALUE "WORLD".
       01  B1         PIC X(5) BASED.
       01  B2         PIC X(5) BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET ADDRESS OF B1 ADDRESS OF B2 TO ADDRESS OF W-A
           DISPLAY B1
           DISPLAY B2
           MOVE "JELLO" TO B1
           DISPLAY W-A
           DISPLAY B2
           SET ADDRESS OF B2 TO ADDRESS OF W-B
           DISPLAY B2
           DISPLAY B1
           STOP RUN.
