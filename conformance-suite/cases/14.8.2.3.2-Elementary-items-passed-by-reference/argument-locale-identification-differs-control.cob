      *>--- conformance-case
      *> id: argument-locale-identification-differs-control
      *> rules: [2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2,
      *>    GR-14.8.2.3.2-L2.2]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.2.1 SR2, the same at §2002:14.7.1.2.1: locale
      *> specifications of an argument and a formal parameter match if
      *> and only if "both specify the LOCALE phrase without a
      *> locale-name or both specify the LOCALE phrase with the same
      *> external identification". Both elements name one locale, under
      *> two locale-names. The control of
      *> argument-locale-identification-differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALOCD1-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS SUITE-LOCALE.
       REPOSITORY.
           CLASS ALOCD1C-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE ALOCD1C-C.
       01 R PIC Z(4)9.99 LOCALE IS LA SIZE IS 20.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE ALOCD1C-C "NEW" RETURNING O
           INVOKE O "GETL" USING R
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM ALOCD1-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. ALOCD1C-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LB IS SUITE-LOCALE.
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
       END CLASS ALOCD1C-C.
