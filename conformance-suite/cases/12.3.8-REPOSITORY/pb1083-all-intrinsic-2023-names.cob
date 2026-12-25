      *>--- conformance-case
      *> id: pb1083-all-intrinsic-2023-names
      *> rules: [SR-12.3.8.3-13]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb1083-all-intrinsic-2023-names-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR13: "If ALL is specified in the intrinsic
      *> format of the function-specifier, none of the names of the
      *> intrinsic functions may be specified as a user-defined word
      *> within the scope of this REPOSITORY paragraph." FIND-STRING is
      *> a function that the 2023 edition added, and no reserved word.
      *> At 2014 the word is free (pb1083_all_intrinsic_edition_names).
      *> Fails if ALL stands for the functions of an older edition alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1083E3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  FIND-STRING PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
