      *>--- conformance-case
      *> id: returning-locale-identification-differs-ok
      *> rules: [2002-SR-14.7.2.2-L3.1, 2014-SR-14.8.2.2-L3.1,
      *>    GR-14.8.3.3-L3.1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of returning-locale-identification-differs:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLOCD1-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS SUITE-LOCALE.
       REPOSITORY.
           CLASS RLOCD1C-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE RLOCD1C-C.
       01 R PIC Z(4)9.99 LOCALE IS LA SIZE IS 20.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE RLOCD1C-C "NEW" RETURNING O
           INVOKE O "GETL" RETURNING R
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM RLOCD1-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. RLOCD1C-C INHERITS FROM BASE.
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
       PROCEDURE DIVISION RETURNING LR.
           MOVE 5 TO LR.
       END METHOD GETL.
       END OBJECT.
       END CLASS RLOCD1C-C.
