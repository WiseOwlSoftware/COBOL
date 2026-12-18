      *>--- conformance-case
      *> id: 2002-SR-7_2_14_2-1
      *> rules: [2002-SR-7.2.14.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.14.2 SR1 (LEAP-SECOND directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>LEAP-SECOND ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAPSEC.
       PROCEDURE DIVISION.
           DISPLAY "LEAP-SECOND OK".
           STOP RUN.
