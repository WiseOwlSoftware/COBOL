      *>--- conformance-case
      *> id: pb7860-picture-floating-then-digit-after-point
      *> rules: [GR-13.18.40.5-6, 1985-GR-VI.5.9.5-7,
      *>     2002-GR-13.16.38.4-6, 2014-GR-13.18.40.4-6,
      *>     SR-13.18.40.6-p2, 2014-SR-13.18.40.5-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7860. The bound of the string that spans the implied
      *> point: "The second way is to represent all of the numeric
      *> character positions by the same insertion symbol" (2023
      *> 13.18.40.5 GR6 b; 2014 13.18.40.4 GR6 b; 2002 13.16.38.4 GR6 b;
      *> 1985 VI.5.9.5 GR7, "The other way is to represent all of the
      *> numeric character positions"). In $$V$9 one position after the
      *> point is a '9', so neither way is written, and the precedence
      *> table has a blank cell where a floating currency symbol right
      *> of the point precedes a '9'. The control is $$V$ of
      *> pb7860_picture_floating_across_implied_point.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7860RF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC $$V$9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
