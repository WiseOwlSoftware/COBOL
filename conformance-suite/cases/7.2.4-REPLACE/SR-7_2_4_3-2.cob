      *>--- conformance-case
      *> id: SR-7_2_4_3-2
      *> rules: [SR-7.2.4.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.4.3 SR2 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.2.4.3 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       REPLACE ==WS-B== BY ==WS-A==.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-C PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
           DISPLAY WS-B. REPLACE OFF.
           DISPLAY WS-C.
           STOP RUN.
