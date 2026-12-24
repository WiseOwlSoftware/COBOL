      *>--- conformance-case
      *> id: suite14_rounded_exact_value_unchanged
      *> rules: [GR-14.7.4.3-3, GR-14.7.4.3-8, GR-14.7.4.3-9,
      *>    2014-GR-14.7.3.2-3, 2014-GR-14.7.3.2-8, 2014-GR-14.7.3.2-9]
      *> accept: {from: 2014}
      *> requires: [A.3-14]
      *> source-format: fixed
      *>---
      *> §2014:14.7.3.2 GR3: "the arithmetic value cannot be exactly
      *> represented in the resultant identifier"
      *> §2014:14.7.3.2 GR8: "the arithmetic value is rounded to the
      *> nearest larger value"
      *> §2014:14.7.3.2 GR9: "the arithmetic value is rounded to the
      *> nearest smaller value"
      *> 2.50 and -2.50 are represented exactly in the resultant, so
      *> none of the three modes changes them; -2.51 is not, and gives
      *> -2.6 away from zero, -2.5 toward the greater value and -2.6
      *> toward the lesser. A compiler that steps to the next value
      *> whenever a mode is written gives 2.6 or 2.4 for the exact
      *> values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WZSW1SN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9V9.
       01 E PIC -9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R ROUNDED MODE IS AWAY-FROM-ZERO
               = 2.50 / 1.0
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS AWAY-FROM-ZERO
               = -2.50 / 1.0
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS AWAY-FROM-ZERO
               = -2.51 / 1.0
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS TOWARD-GREATER
               = 2.50 / 1.0
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS TOWARD-GREATER
               = -2.50 / 1.0
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS TOWARD-GREATER
               = -2.51 / 1.0
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS TOWARD-LESSER
               = 2.50 / 1.0
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS TOWARD-LESSER
               = -2.50 / 1.0
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS TOWARD-LESSER
               = -2.51 / 1.0
           MOVE R TO E
           DISPLAY E
           STOP RUN.
