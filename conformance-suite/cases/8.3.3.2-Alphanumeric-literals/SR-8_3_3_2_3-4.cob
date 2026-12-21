      *>--- conformance-case
      *> id: SR-8_3_3_2_3-4
      *> rules: [SR-8.3.3.2.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.2.3 SR4 (Alphanumeric literals). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.3.3.2.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUOTLIT.
       PROCEDURE DIVISION.
           DISPLAY "A""B"
           DISPLAY 'A''B'
           DISPLAY "A'""B"
           STOP RUN.
