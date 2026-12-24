      *>--- conformance-case
      *> id: 2014-SR-11_6_2-5-legal
      *> rules: [2014-SR-11.6.2-5]
      *> accept: [2014]
      *> requires: [2014-A.4.4, 2014-A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.6.2 SR5 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. VI1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 T PIC X(5).
       PROCEDURE DIVISION USING BY REFERENCE G.
       END METHOD TAKE.
       END INTERFACE VI1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. VI2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 T PIC X(9).
       PROCEDURE DIVISION USING BY REFERENCE G.
       END METHOD TAKE.
       END INTERFACE VI2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. VI3 INHERITS FROM VI1 VI2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE VI1
           INTERFACE VI2.
       END INTERFACE VI3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R18M.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM R18M.
