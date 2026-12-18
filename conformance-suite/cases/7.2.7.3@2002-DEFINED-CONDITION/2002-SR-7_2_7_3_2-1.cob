      *>--- conformance-case
      *> id: 2002-SR-7_2_7_3_2-1
      *> rules: [2002-SR-7.2.7.3.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.7.3.2 SR1 (Defined condition). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFCOND2.
       >>DEFINE DEFINEDX AS 1
       PROCEDURE DIVISION.
       >>IF DEFINEDX IS DEFINED
           DISPLAY "DEFINEDX DEFINED"
       >>ELSE
           DISPLAY "DEFINEDX NOT DEFINED"
       >>END-IF
           STOP RUN.
