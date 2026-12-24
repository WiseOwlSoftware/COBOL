      *>--- conformance-case
      *> id: suite14_flag_02_move_occurs_depending_control
      *> rules: [GR-7.3.14.4-5, 2014-GR-7.3.11.3-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR5: "If the FLAG-02 directive is not
      *> specified, the default for all options is off." The control of
      *> suite14_flag_02_move_occurs_depending: the same program
      *> without the directive. That test fails when the marked line is
      *> flagged here too. Fails if the program is not accepted or
      *> prints another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WT768SJC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9 VALUE 3.
          05 T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "A" TO T(1) T(2) T(3)
<<         MOVE G TO G
           DISPLAY T(1) T(2) T(3)
           STOP RUN.
