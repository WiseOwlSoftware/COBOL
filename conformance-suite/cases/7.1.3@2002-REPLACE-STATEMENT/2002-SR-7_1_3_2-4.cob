      *>--- conformance-case
      *> id: 2002-SR-7_1_3_2-4
      *> rules: [2002-SR-7.1.3.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR4 (REPLACE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPEMPTY.
       PROCEDURE DIVISION.
           REPLACE ==DISPLAY "NO"== BY ====.
       MAIN-PARA.
           DISPLAY "YES"
           DISPLAY "NO"
           DISPLAY "END"
           STOP RUN.
