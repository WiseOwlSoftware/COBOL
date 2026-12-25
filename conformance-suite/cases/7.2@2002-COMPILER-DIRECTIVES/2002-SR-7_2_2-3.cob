      *>--- conformance-case
      *> id: 2002-SR-7_2_2-3
      *> rules: [2002-SR-7.2.2-3, 2014-SR-7.3.2-3, SR-7.3.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:7.2.2 SR3 (Compiler directives). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT IS FIXED *> directive in program-text area
       >>DEFINE MY-FLAG AS 1 *> only an inline comment follows
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRTEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF MY-FLAG = 1 *> condition true
           DISPLAY "FLAG SET"
           >>ELSE
           DISPLAY "FLAG NOT SET"
           >>END-IF
           DISPLAY "DONE"
           STOP RUN.
