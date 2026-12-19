      *>--- conformance-case
      *> id: FMT-7_3_2
      *> rules: [FMT-7.3.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.2 (Compiler directives). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.3.24.3 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT IS FIXED
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TESTDIR.
       PROCEDURE DIVISION.
           DISPLAY "DIRECTIVE ACCEPTED"
           STOP RUN.
