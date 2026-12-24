      *>--- conformance-case
      *> id: suite14_flag_02_turn_ec_program_not_found
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR4b: "EC-PROGRAM-NOT-FOUND shall be flagged if"
      *> A TURN directive for EC-PROGRAM-NOT-FOUND in a program that
      *> calls a function is flagged. The warning changes no result.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WQVKOEO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON
       >>TURN EC-PROGRAM-NOT-FOUND CHECKING ON
           COMPUTE N = FUNCTION ABS(-3)
           DISPLAY N
           STOP RUN.
