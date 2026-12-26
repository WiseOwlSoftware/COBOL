      *>--- conformance-case
      *> id: argument-period-symbol-comma-clause-in-the-program-alone
      *> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2,
      *>    2002-SR-14.7.1.2.1-L2.2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text
      *>    states the rule among its general rules of conformance"}
      *> control: strong02_decimal_point_is_comma_in_both_or_in_neither
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.2.1 SRL2.2b: "Period picture symbols match if and
      *> only if the DECIMAL-POINT IS COMMA clause is in effect for both
      *> the activating and the activated runtime elements or for
      *> neither of them."
      *> The two PICTURE clauses are written alike, but the
      *> DECIMAL-POINT IS COMMA clause is in effect for the program and
      *> not for the class: the period is an insertion character in one
      *> and the decimal separator in the other. Fails if the marked
      *> line is accepted in silence, as by a compiler that looks for
      *> the clause only in the activated element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504PD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS M504PDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE M504PDC.
       01 R PIC 9.999.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE M504PDC "NEW" RETURNING O
           MOVE 12 TO R
<<         INVOKE O "GIVE" USING R
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM M504PD.
       IDENTIFICATION DIVISION.
       CLASS-ID. M504PDC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9.999.
       PROCEDURE DIVISION USING L.
       M-P.
           DISPLAY L.
       END METHOD GIVE.
       END OBJECT.
       END CLASS M504PDC.
