      *>--- conformance-case
      *> id: returning-locale-identification-differs
      *> rules: [2002-SR-14.7.2.2-L3.1, 2014-SR-14.8.2.2-L3.1,
      *>    GR-14.8.3.3-L3.1]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the 2023 text states the exception among its general
      *>    rules; both operands are in the compilation group"}
      *> control: returning-locale-identification-differs-ok
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2), returning
      *> items: locale specifications with a locale-name match only
      *> where both have "the same external identification". The
      *> activating element names one locale and the activated one
      *> another. The control names the same locale in both. Fails if
      *> the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLOCD1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS SUITE-LOCALE.
       REPOSITORY.
           CLASS RLOCD1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE RLOCD1C.
       01 R PIC Z(4)9.99 LOCALE IS LA SIZE IS 20.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE RLOCD1C "NEW" RETURNING O
<<         INVOKE O "GETL" RETURNING R
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM RLOCD1.
       IDENTIFICATION DIVISION.
       CLASS-ID. RLOCD1C INHERITS FROM BASE.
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
       PROCEDURE DIVISION RETURNING LR.
           MOVE 5 TO LR.
       END METHOD GETL.
       END OBJECT.
       END CLASS RLOCD1C.

