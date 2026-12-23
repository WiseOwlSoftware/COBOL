      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-4-legal
      *> rules: [2014-SR-13.18.42.2-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.42.2 SR4 (PROPERTY clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r42 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:13.18.42.2 SR4. The control: the same three classes,
      *> the property of CC named M, are accepted, and the program
      *> after the class runs.
       IDENTIFICATION DIVISION.
       CLASS-ID. CA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1 PROPERTY.
       END OBJECT.
       END CLASS CA.

       IDENTIFICATION DIVISION.
       CLASS-ID. CB INHERITS FROM CA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CA.
       IDENTIFICATION DIVISION.
       OBJECT.

       END OBJECT.
       END CLASS CB.

       IDENTIFICATION DIVISION.
       CLASS-ID. CC INHERITS FROM CB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC 9 VALUE 2 PROPERTY.
       END OBJECT.
       END CLASS CC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CT4INDI.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "COMPILED"
           STOP RUN.
       END PROGRAM CT4INDI.
