      *>--- conformance-case
      *> id: 2002-SR-7_1_3_2-7
      *> rules: [2002-SR-7.1.3.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR7 (REPLACE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPPART.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AA-X PIC X(2) VALUE "AA".
       01 BB-X PIC X(2) VALUE "BB".
       PROCEDURE DIVISION.
       REPLACE LEADING ==AA== BY ==BB==.
       MAIN-PARA.
           DISPLAY AA-X.
       REPLACE OFF.
           DISPLAY AA-X.
           STOP RUN.
