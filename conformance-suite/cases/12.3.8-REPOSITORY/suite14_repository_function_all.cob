      *>--- conformance-case
      *> id: suite14_repository_function_all
      *> rules: [FMT-12.3.8.2, 2014-FMT-12.3.7.1, 2002-FMT-12.2.7.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.3 GR13: "None"
      *> FUNCTION ALL INTRINSIC, the second alternative of the intrinsic
      *> function-specifier, lets MAX be written without the word
      *> FUNCTION. The control of the cases that break the format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1TP2RQS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = MAX(3 7 5)
           DISPLAY R
           STOP RUN.
