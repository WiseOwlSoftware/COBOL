      *>--- conformance-case
      *> id: strong14_nearest_modes_away_from_the_tie
      *> rules: [GR-14.7.4.3-5, GR-14.7.4.3-6, GR-14.7.4.3-10,
      *>    2014-GR-14.7.3.2-5, 2014-GR-14.7.3.2-6,
      *>    2014-GR-14.7.3.2-10]
      *> accept: {from: 2014}
      *> requires: [A.3-14]
      *> source-format: fixed
      *>---
      *> §2023:14.7.4.3 GR5, GR6 and GR10 (§2014:14.7.3.2 GR5, GR6,
      *> GR10): the two NEAREST phrases round "to the nearest value
      *> that can be represented"; only "if two such values are equally
      *> near" does the even digit or the value nearest to zero decide.
      *> TRUNCATION, specified or implied, takes "the nearest value
      *> nearer to zero". 2.7 is not a tie: a mode that always goes to
      *> zero, or always to the even digit, stores 2 there. 3.5 is a
      *> tie: its even neighbour is the one farther from zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NEAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9.
       01 E PIC -9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R ROUNDED MODE IS NEAREST-EVEN = 2.7
           PERFORM SHOW-P
           COMPUTE R ROUNDED MODE IS NEAREST-EVEN = 2.2
           PERFORM SHOW-P
           COMPUTE R ROUNDED MODE IS NEAREST-EVEN = 2.5
           PERFORM SHOW-P
           COMPUTE R ROUNDED MODE IS NEAREST-EVEN = 3.5
           PERFORM SHOW-P
           COMPUTE R ROUNDED MODE IS NEAREST-EVEN = -3.5
           PERFORM SHOW-P
           DISPLAY "TOWARD ZERO"
           COMPUTE R ROUNDED MODE IS NEAREST-TOWARD-ZERO = 2.7
           PERFORM SHOW-P
           COMPUTE R ROUNDED MODE IS NEAREST-TOWARD-ZERO = 2.2
           PERFORM SHOW-P
           COMPUTE R ROUNDED MODE IS NEAREST-TOWARD-ZERO = 3.5
           PERFORM SHOW-P
           COMPUTE R ROUNDED MODE IS NEAREST-TOWARD-ZERO = -2.7
           PERFORM SHOW-P
           COMPUTE R ROUNDED MODE IS NEAREST-TOWARD-ZERO = -3.5
           PERFORM SHOW-P
           DISPLAY "TRUNCATION"
           COMPUTE R ROUNDED MODE IS TRUNCATION = 2.7
           PERFORM SHOW-P
           COMPUTE R ROUNDED MODE IS TRUNCATION = -2.7
           PERFORM SHOW-P
           COMPUTE R = -2.7
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           MOVE R TO E
           DISPLAY E.
