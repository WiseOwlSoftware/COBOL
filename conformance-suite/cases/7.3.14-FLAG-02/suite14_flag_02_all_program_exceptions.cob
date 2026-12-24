      *>--- conformance-case
      *> id: suite14_flag_02_all_program_exceptions
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR4a: "ALL: All of the options apply."
      *> ALL applies every option, here EC-PROGRAM-EXCEPTIONS. The
      *> warning changes no result.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W909YJN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 ALL ON
       >>TURN EC-PROGRAM CHECKING ON
           COMPUTE N = FUNCTION ABS(-3)
           DISPLAY N
           STOP RUN.
