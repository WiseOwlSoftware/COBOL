      *>--- conformance-case
      *> id: strong14-argument-period-decimal-point-differs
      *> rules: [2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2,
      *>    GR-14.8.2.3.2-L2.2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text
      *>    states the rule among its general rules of conformance"}
      *> control: suite14_argument_currency_strings_equal
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.2.1 SR2 b), the same at §2002:14.7.1.2.1: "Period
      *> picture symbols match if and only if the DECIMAL-POINT IS
      *> COMMA clause is in effect for both the activating and the
      *> activated runtime elements or for neither of them." It is in
      *> effect for the method alone, and the two pictures, alike in
      *> their characters, hold a period and no comma. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PDPD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14PDPDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S14PDPDC.
       01 R PIC Z9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S14PDPDC "NEW" RETURNING O
           MOVE 12 TO R
<<         INVOKE O "GIVE" USING R
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM S14PDPD.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14PDPDC INHERITS FROM BASE.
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
       01 L PIC Z9.99.
       PROCEDURE DIVISION USING L.
       M-P.
           DISPLAY L.
       END METHOD GIVE.
       END OBJECT.
       END CLASS S14PDPDC.
