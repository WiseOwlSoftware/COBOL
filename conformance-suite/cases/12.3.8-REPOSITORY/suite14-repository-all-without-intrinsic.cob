      *>--- conformance-case
      *> id: suite14-repository-all-without-intrinsic
      *> rules: [FMT-12.3.8.2, 2014-FMT-12.3.7.1, 2002-FMT-12.2.7.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_repository_function_all
      *> source-format: fixed
      *>---
      *> INTRINSIC is a required word of the format that has ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1PLR4EN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         FUNCTION ALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION MAX(3 7 5)
           DISPLAY R
           STOP RUN.
