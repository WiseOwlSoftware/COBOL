      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-3
      *> rules: [2002-SR-13.16.38.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR3 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC x(5) VALUE "HELLO".
       01 WS-B PIC 9(3)v99 VALUE 12.5.
       01 WS-C PIC zz9.99.
       PROCEDURE DIVISION.
           MOVE WS-B TO WS-C
           DISPLAY WS-A
           DISPLAY WS-C
           STOP RUN.
