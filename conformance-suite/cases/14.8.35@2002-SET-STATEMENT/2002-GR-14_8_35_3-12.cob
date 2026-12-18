      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-12
      *> rules: [2002-GR-14.8.35.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.3 GR12 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETADDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC X(5) VALUE "HELLO".
       01 W2 PIC X(5) VALUE "WORLD".
       01 B  PIC X(5) BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET ADDRESS OF B TO ADDRESS OF W1
           DISPLAY B
           MOVE "JELLO" TO B
           DISPLAY W1
           SET ADDRESS OF B TO ADDRESS OF W2
           DISPLAY B
           DISPLAY W1
           STOP RUN.
