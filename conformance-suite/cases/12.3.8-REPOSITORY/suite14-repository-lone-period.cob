      *>--- conformance-case
      *> id: suite14-repository-lone-period
      *> rules: [FMT-12.3.8.2, 2014-FMT-12.3.7.1, 2002-FMT-12.2.7.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_repository_function_all
      *> source-format: fixed
      *>---
      *> The second period belongs to the optional group of specifiers
      *> and none is written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1UFM95S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     REPOSITORY. .
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION MAX(3 7 5)
           DISPLAY R
           STOP RUN.
