      *>--- conformance-case
      *> id: 2002-FMT-15_22_1
      *> rules: [2002-FMT-15.22.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.22.1 (E function). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TESTE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.9999.
       PROCEDURE DIVISION.
           COMPUTE X = FUNCTION E.
           DISPLAY X.
           STOP RUN.
