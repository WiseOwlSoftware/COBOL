      *>--- conformance-case
      *> id: second-function-name-of-a-function-specifier-as-data-name
      *> rules: [2002-SR-8.3.1.1-5, 2014-SR-8.3.1.1-5, SR-8.3.2.1-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: function-name-of-a-function-specifier-as-data-name-control
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1 SR5: "Intrinsic-function-names may be used as
      *> user-defined words and system-names, except for — intrinsic
      *> function names LENGTH, RANDOM, SIGN, and SUM; and — intrinsic
      *> function names identified in a function-specifier in the
      *> REPOSITORY paragraph." The function-specifier identifies two
      *> functions, and the data-name is the second.
      *> Fails if only the first function-name of a function-specifier
      *> is kept from use as a user-defined word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR5SPEC2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION MIN MAX INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 MAX PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
