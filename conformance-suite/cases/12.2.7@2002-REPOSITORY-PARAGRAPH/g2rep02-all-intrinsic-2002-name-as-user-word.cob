      *>--- conformance-case
      *> id: g2rep02-all-intrinsic-2002-name-as-user-word
      *> rules: [2002-SR-12.2.7.2-13, 2014-SR-12.3.7.2-13,
      *>    SR-12.3.8.3-13, SR-8.3.2.1-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2rep02-all-intrinsic-2002-name-as-user-word-control
      *> source-format: fixed
      *>---
      *> §2002:12.2.7.2 SR13 (§2014:12.3.7.2 SR13, §2023:12.3.8.3
      *> SR13): "none of the names of the intrinsic functions may be
      *> specified as a user-defined word within the scope of this
      *> REPOSITORY paragraph"
      *> ABS is the name of an intrinsic function in the three editions,
      *> added by the 2002 edition, and no reserved word, so its data
      *> description entry violates this rule alone.
      *> Fails if only the names of the 1985 functions are looked for.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REP02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  ABS PIC X VALUE "7".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
