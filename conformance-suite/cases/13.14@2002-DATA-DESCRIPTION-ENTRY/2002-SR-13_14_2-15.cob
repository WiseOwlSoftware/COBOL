      *>--- conformance-case
      *> id: 2002-SR-13_14_2-15
      *> rules: [2002-SR-13.14.2-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR15 (Data description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC     PIC X(5) VALUE "HELLO".
       01 NUMSRC  PIC 9(3) VALUE 123.
       01 BX      PIC X(5) BASED.
       77 BN      PIC 9(3) BASED.
       01  BN-E PIC ZZ9.
       PROCEDURE DIVISION.
           SET ADDRESS OF BX TO ADDRESS OF SRC
           DISPLAY BX
           MOVE "WORLD" TO BX
           DISPLAY SRC
           SET ADDRESS OF BN TO ADDRESS OF NUMSRC
           MOVE BN TO BN-E
           DISPLAY BN-E
           STOP RUN.
