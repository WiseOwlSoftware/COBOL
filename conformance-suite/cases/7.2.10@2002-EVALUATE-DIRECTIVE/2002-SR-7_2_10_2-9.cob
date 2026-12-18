      *>--- conformance-case
      *> id: 2002-SR-7_2_10_2-9
      *> rules: [2002-SR-7.2.10.2-9]
      *> accept: [2002]
      *> files: [NESTED.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.10.2 SR9 (EVALUATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE MODE-VAL AS 2
       >>EVALUATE MODE-VAL
       >>WHEN 1
           DISPLAY "ONE"
       >>WHEN 2
           DISPLAY "TWO"
           COPY NESTED.
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
