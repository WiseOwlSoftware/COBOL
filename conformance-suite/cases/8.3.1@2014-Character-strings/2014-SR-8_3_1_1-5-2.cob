      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1-5-2
      *> rules: [2002-SR-8.3.1.1-5, 2014-SR-8.3.1.1-5, SR-8.3.2.1-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_3_1_1-5-control
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1 SR5: "Intrinsic-function-names may be used as
      *> user-defined words and system-names, except for — intrinsic
      *> function names LENGTH, RANDOM, SIGN, and SUM; and — intrinsic
      *> function names identified in a function-specifier in the
      *> REPOSITORY paragraph." RANDOM is one of the four.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR5-RANDOM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 RANDOM PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
