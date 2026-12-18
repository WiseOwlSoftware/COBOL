      *>--- conformance-case
      *> id: 2002-SR-11_5_2-4
      *> rules: [2002-SR-11.5.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.5.2 SR4 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. HOLDER USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETIT.
       END INTERFACE HOLDER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PARAMETERIZED INTERFACE ACCEPTED"
           STOP RUN.
       END PROGRAM MAINPROG.
