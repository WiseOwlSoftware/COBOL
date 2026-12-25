      *>--- conformance-case
      *> id: standard_arithmetic_underflow_is_fatal_2002
      *> rules: [2002-GR-14.6.4-L3.4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.6.4: with no SIZE ERROR phrase, when an operation on a
      *> standard intermediate data item would be outside of the allowed
      *> range, "the applicable EC-SIZE exception condition, either
      *> EC-SIZE-OVERFLOW or EC-SIZE-UNDERFLOW, is set to exist, and
      *> processing proceeds as specified in 14.5.12.1.2, Fatal
      *> exception conditions. If a NOT SIZE ERROR phrase is specified,
      *> it is ignored."
      *> 10 ** -1200 is nearer to zero than the range allows, whose
      *> limit is 10 ** -999 (§2002:8.8.1.3.1.1). No declarative
      *> applies, so the run unit ends at the COMPUTE.
      *> Fails with END if an underflow stores zero and goes on, where
      *> an overflow ends the run unit.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031UFA.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TENTH PIC V9 VALUE .1.
       01 E PIC 999 VALUE 600.
       01 W PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
           COMPUTE W = TENTH ** E * TENTH ** E
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR"
           END-COMPUTE
           DISPLAY "END"
           STOP RUN.
