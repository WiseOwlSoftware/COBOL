      *>--- conformance-case
      *> id: g2str03-numeric-literal-control
      *> rules: [SR-14.9.43.3-1, 2014-SR-14.9.39.2-1,
      *>    2002-SR-14.8.39.2-1, 1985-SR-VI.6.25.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of g2str03-numeric-literal: both literals are
      *> alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2STR03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R               PIC X(6) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           STRING "A" "12" DELIMITED BY SIZE INTO R
           DISPLAY R
           STOP RUN.
