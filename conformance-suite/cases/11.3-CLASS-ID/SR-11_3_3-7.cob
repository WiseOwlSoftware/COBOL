      *>--- conformance-case
      *> id: SR-11_3_3-7
      *> rules: [SR-11.3.3-7]
      *> accept: {from: 2023}
      *> requires: [A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.3.3 SR7 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CLSA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "FROM A".
       END METHOD MA.
       END FACTORY.
       END CLASS CLSA.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLSB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "FROM B".
       END METHOD MB.
       END FACTORY.
       END CLASS CLSB.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLSC INHERITS CLSA CLSB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLSA
           CLASS CLSB.
       END CLASS CLSC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLSC.
       PROCEDURE DIVISION.
           INVOKE CLSC "MA"
           INVOKE CLSC "MB"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPGM.
