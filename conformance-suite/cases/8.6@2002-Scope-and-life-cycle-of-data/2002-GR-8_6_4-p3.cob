      *>--- conformance-case
      *> id: 2002-GR-8_6_4-p3
      *> rules: [2002-GR-8.6.4-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.4 p3 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "AAA".
       01 B PIC X(3) VALUE "BBB".
       01 X PIC X(3) BASED.
       PROCEDURE DIVISION.
           SET ADDRESS OF X TO ADDRESS OF A
           DISPLAY X
           SET ADDRESS OF X TO ADDRESS OF B
           DISPLAY X
           MOVE "ZZZ" TO X
           DISPLAY A
           DISPLAY B
           STOP RUN.
