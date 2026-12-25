      *>--- conformance-case
      *> id: flag_85_all_function_argument
      *> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
      *> accept: [2002, 2014]
      *> flag: {kind: directive, at: [2002, 2014]}
      *> control: flag_85_function_argument_control
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.3 GR4 (§2014:7.3.12.3 GR4) a: "ALL: All of the
      *> options apply." ALL applies every option, here
      *> FUNCTION-ARGUMENT. The marked line is one that no other option
      *> flags.
      *> Fails if ALL leaves the option out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF27.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC 9.
       01 R1-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAX"
       >>FLAG-85 ALL ON
<<         COMPUTE R1 = FUNCTION MAX (FUNCTION RANDOM (3) 2)
           MOVE R1 TO R1-E
           DISPLAY R1-E
           STOP RUN.
