      *>--- conformance-case
      *> id: strong02_argument_period_symbol_the_same
      *> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2,
      *>    2002-SR-14.7.1.2.1-L2.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of strong02-argument-period-symbol-differs: the
      *> DECIMAL-POINT IS COMMA clause is in effect for neither of the
      *> runtime elements, so the period picture symbols match.
       PROGRAM-ID. S02PSAC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02PSBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.25 TO R
           INVOKE S02PSBC "GIVE" USING R
           STOP RUN.
       END PROGRAM S02PSAC.
       CLASS-ID. S02PSBC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9.999.
       PROCEDURE DIVISION USING L.
       M-P.
           DISPLAY "PARAMETER " L.
       END METHOD GIVE.
       END FACTORY.
       END CLASS S02PSBC.
