*>--- conformance-case
*> id: pb138_continue_after
*> rules: [SR-14.9.9.3-1, GR-14.9.9.4-1, GR-14.6.13.1.6-T13.17,
*>    FMT-14.9.9.2]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
      *> kb/Work PB138 - CONTINUE AFTER whole. (1) The 14.6.13.1.4 nonfatal DISPATCH: a negative interval
      *> under CHECKING ON runs the matching USE declarative - BOTH handler lines print (the old site
      *> recorded the status and never dispatched; the generated handler pc was dead code) - and execution
      *> resumes (AFTER-NEG). (2) An interval with more fraction digits than the implementor's m (GR1) is
      *> truncated by the implicit COMPUTE without ROUNDED: the program continues after at most a second.
      *> (3) An interval of exactly zero is not "less than zero" (14.6.13.1.6 Table 13), so it raises nothing and
      *> AFTER-ZERO is the first line: a compiler that tests for not greater than zero runs the handler before it.
      >>TURN EC-CONTINUE-LESS-THAN-ZERO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NEG PIC S9V9 VALUE -0.5.
       01 W-FRAC PIC 9V9(17) VALUE 0.99999999999999999.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-CONTINUE-LESS-THAN-ZERO.
       H-1.
           DISPLAY "HANDLER-A"
           CONTINUE
           DISPLAY "HANDLER-B".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN.
           CONTINUE AFTER 0 SECONDS
           DISPLAY "AFTER-ZERO"
           CONTINUE AFTER W-NEG SECONDS
           DISPLAY "AFTER-NEG"
           CONTINUE AFTER W-FRAC SECONDS
           DISPLAY "AFTER-FRAC"
           STOP RUN.
