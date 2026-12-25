      *>--- conformance-case
      *> id: strong02-argument-period-symbol-differs
      *> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2,
      *>    2002-SR-14.7.1.2.1-L2.2, SR-14.9.23.3-5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text
      *>    states the rule among its general rules of conformance"}
      *> control: strong02_argument_period_symbol_the_same
      *> source-format: fixed
      *>---
      *> §2002:14.7.1.2.1 (§2014:14.8.1.2.1, §2023:14.8.2.3.2): "Period
      *> picture symbols match if and only if the DECIMAL-POINT IS
      *> COMMA clause is in effect for both the activating and the
      *> activated runtime elements or for neither of them."
      *> The two PICTURE clauses are written alike, but the
      *> DECIMAL-POINT IS COMMA clause is in effect for the class and
      *> not for the program: the period is the decimal separator in
      *> one and an insertion character in the other.
      *> Fails if the marked line is accepted in silence.
       PROGRAM-ID. S02PSA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02PSB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.25 TO R
<<         INVOKE S02PSB "GIVE" USING R
           STOP RUN.
       END PROGRAM S02PSA.
       CLASS-ID. S02PSB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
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
       END CLASS S02PSB.
