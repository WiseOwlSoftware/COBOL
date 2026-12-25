      *>--- conformance-case
      *> id: validate_the_period_of_a_suppressed_fraction
      *> rules: [2002-GR-13.16.38.3-14, 2014-GR-13.18.40.3-14,
      *>    GR-13.18.40.4-15]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.4 GR15 (§2014:13.18.40.3 GR14, §2002:13.16.38.3
      *> GR14), for PIC ZZ.ZZ: "The symbol '.' (period) represents a
      *> character position that will be checked to contain the character
      *> period." A Z right of the point is a digit unless it is the
      *> rightmost digit position of an item whose content is zero.
      *> VALUE: a space, 1.50 is what editing gives, valid. NO POINT: a
      *> space for the period, with digits on both sides, invalid. POINT
      *> ALONE: the first position after the period is a space, invalid.
      *> The zero that MOVE stores, all spaces, is not here: whether it
      *> is compatible is the implementor's
      *> (pb7750_validate_edited_zero).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALPERIOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC ZZ.ZZ.
       01  S PIC X
           VALIDATE-STATUS "E" WHEN ERROR FOR N
           VALIDATE-STATUS "K" WHEN NO ERROR FOR N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE " 1.50" TO G. VALIDATE G. DISPLAY "VALUE " S.
           MOVE " 1 50" TO G. VALIDATE G. DISPLAY "NO POINT " S.
           MOVE "  .  " TO G. VALIDATE G. DISPLAY "POINT ALONE " S.
           STOP RUN.
