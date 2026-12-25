      *>--- conformance-case
      *> id: suite14-argument-decimal-point-differs
      *> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2,
      *>    2002-SR-14.7.1.2.1-L2.2, GR-14.8.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text
      *>    states the rule among its general rules of conformance"}
      *> control: suite14_argument_currency_strings_equal
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.2.1 SRL2.2b: "Comma picture symbols match if and
      *> only if the DECIMAL-POINT IS COMMA clause is in effect for both
      *> the activating and the activated runtime elements or for
      *> neither of them."
      *> The two PICTURE clauses are written alike, but the
      *> DECIMAL-POINT IS COMMA clause is in effect for the class and
      *> not for the program: the comma is an insertion character in one
      *> and the decimal separator in the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1B4P7ZB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1B4P7ZBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1B4P7ZBC.
       01 R PIC 9,999.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1B4P7ZBC "NEW" RETURNING O
           MOVE 12 TO R
<<         INVOKE O "GIVE" USING R
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM W1B4P7ZB.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1B4P7ZBC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9,999.
       PROCEDURE DIVISION USING L.
       M-P.
           DISPLAY L.
       END METHOD GIVE.
       END OBJECT.
       END CLASS W1B4P7ZBC.
