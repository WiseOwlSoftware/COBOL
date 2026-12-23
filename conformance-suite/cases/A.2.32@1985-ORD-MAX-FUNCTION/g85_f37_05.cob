      *>--- conformance-case
      *> id: g85_f37_05
      *> rules: [1989-RV-A.2.32.4-1]
      *> accept: [85, 2002]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD-MAX) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD-MAX compares
      *> "according to the rules for simple conditions" (§1989:A.2.32.4
      *> RV2). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.32.4 RV1 - ORD-MAX returns the position of the
      *> argument with the greatest value, compared as simple conditions
      *> do (§1985:VI.6.3.1.1.1 numeric by algebraic value;
      *> §1985:VI.6.3.1.1.2 nonnumeric by the collating sequence). (3 9
      *> 2 7) -> 2; (N2=-1.25 N1=7 0.125) -> 2; (M5=-5 M2=-2 M9=-9) ->
      *> 2, where a magnitude comparison gives 3; ("APPLE" "PEAR" "FIG")
      *> -> 2 (P > F > A in any native letter order); one argument -> 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3705.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1      PIC 9(3)    VALUE 7.
       01 N2      PIC S9V99   VALUE -1.25.
       01 M2      PIC S9      VALUE -2.
       01 M5      PIC S9      VALUE -5.
       01 M9      PIC S9      VALUE -9.
       01 K       PIC 99.
       01  K-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE K = FUNCTION ORD-MAX (3 9 2 7).
           MOVE K TO K-E
           DISPLAY K-E.
           COMPUTE K = FUNCTION ORD-MAX (N2 N1 0.125).
           MOVE K TO K-E
           DISPLAY K-E.
           COMPUTE K = FUNCTION ORD-MAX (M5 M2 M9).
           MOVE K TO K-E
           DISPLAY K-E.
           COMPUTE K = FUNCTION ORD-MAX ("APPLE" "PEAR" "FIG").
           MOVE K TO K-E
           DISPLAY K-E.
           COMPUTE K = FUNCTION ORD-MAX (5).
           MOVE K TO K-E
           DISPLAY K-E.
           STOP RUN.
