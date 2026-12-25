      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-2-legal
      *> rules: [2014-SR-13.18.42.2-2, 2002-SR-13.16.40.2-2,
      *>    SR-13.18.42.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_42_2-2: the same program without
      *> the OCCURS clause.
       IDENTIFICATION DIVISION.
       CLASS-ID. PC5 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 E PIC 9 PROPERTY.
       END OBJECT.
       END CLASS PC5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CT2CONT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "COMPILED"
           STOP RUN.
       END PROGRAM CT2CONT.
