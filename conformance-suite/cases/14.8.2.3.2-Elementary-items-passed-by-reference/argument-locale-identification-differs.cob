      *>--- conformance-case
      *> id: argument-locale-identification-differs
      *> rules: [2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2,
      *>    GR-14.8.2.3.2-L2.2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the 2023 text states the exception among its general
      *>    rules; both operands are in the compilation group"}
      *> control: argument-locale-identification-differs-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.2.1 SR2, the same at §2002:14.7.1.2.1: locale
      *> specifications of an argument and a formal parameter match if
      *> and only if "both specify the LOCALE phrase without a
      *> locale-name or both specify the LOCALE phrase with the same
      *> external identification". The activating element names one
      *> locale and the activated one another. The control names the
      *> same locale in both. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALOCD1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS SUITE-LOCALE.
       REPOSITORY.
           CLASS ALOCD1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE ALOCD1C.
       01 R PIC Z(4)9.99 LOCALE IS LA SIZE IS 20.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE ALOCD1C "NEW" RETURNING O
<<         INVOKE O "GETL" USING R
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM ALOCD1.
       IDENTIFICATION DIVISION.
       CLASS-ID. ALOCD1C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LB IS SUITE-LOCALE-2.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC Z(4)9.99 LOCALE IS LB SIZE IS 20.
       PROCEDURE DIVISION USING LR.
           MOVE 5 TO LR.
       END METHOD GETL.
       END OBJECT.
       END CLASS ALOCD1C.

