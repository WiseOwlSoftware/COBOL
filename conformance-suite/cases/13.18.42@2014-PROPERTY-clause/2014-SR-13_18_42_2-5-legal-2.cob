      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-5-legal-2
      *> rules: [2014-SR-13.18.42.2-5, SR-13.18.42.3-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:13.18.42.2 SR5 and §2023:13.18.42.3 SR5. The control of
      *> 2014-SR-13_18_42_2-5-2: the same PROPERTY WITH NO GET clause
      *> without the CONSTANT RECORD clause is accepted, and the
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
       01 C.
          05 K PIC 9 VALUE 1 PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CT5NOGE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "COMPILED"
           STOP RUN.
       END PROGRAM CT5NOGE.
