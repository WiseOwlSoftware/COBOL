      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-13
      *> rules: [2014-SR-12.3.7.2-13, SR-12.3.8.3-13]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-12_3_7_2-13-control
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.2 SR13 (§2023:12.3.8.3 SR13): "If ALL is specified
      *> in the intrinsic format of the function-specifier, none of the
      *> names of the intrinsic functions may be specified as a
      *> user-defined word within the scope of this REPOSITORY
      *> paragraph." FORMATTED-CURRENT-DATE is a function that the 2014
      *> edition added (§2014:15.34), and no reserved word.
      *> Fails if ALL stands for the functions of the 2002 edition alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021A13.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  FORMATTED-CURRENT-DATE PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
