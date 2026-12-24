      *>--- conformance-case
      *> id: SR-7_3_19_3-1
      *> rules: [SR-7.3.19.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.19.3 SR1 (PAGE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if the comment-text is checked or executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGETEST.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE".
       >>PAGE DISPLAY "WRONG" $ % & ' ( ) ; : ? ! # @ + - / = .
           DISPLAY "AFTER".
           STOP RUN.
