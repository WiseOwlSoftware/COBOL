      *>--- conformance-case
      *> id: GR-7_3_4-5
      *> rules: [GR-7.3.4-5, 2014-GR-7.3.3-4, 2002-GR-7.2.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.4 GR5 (Compiler directives). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRFLOW.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF MY-FLAG IS DEFINED
           DISPLAY "EARLY DEFINED"
       >>ELSE
           DISPLAY "EARLY UNDEFINED"
       >>END-IF
           PERFORM P2
           STOP RUN.
       P1.
           DISPLAY "NEVER".
       >>DEFINE MY-FLAG AS 1
       P2.
       >>IF MY-FLAG IS DEFINED
           DISPLAY "LATE DEFINED"
       >>ELSE
           DISPLAY "LATE UNDEFINED"
       >>END-IF
           .
