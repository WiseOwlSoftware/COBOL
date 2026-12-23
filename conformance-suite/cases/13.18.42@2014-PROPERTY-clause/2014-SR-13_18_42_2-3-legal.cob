      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-3-legal
      *> rules: [2014-SR-13.18.42.2-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.42.2 SR3 (PROPERTY clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r42 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:13.18.42.2 SR3. The control: the clause on the
      *> elementary item of the same group is accepted, and the
      *> program after the class runs.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CT3GROU.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "COMPILED"
           STOP RUN.
       END PROGRAM CT3GROU.
