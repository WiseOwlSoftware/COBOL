      *>--- conformance-case
      *> id: suite14_options_paragraph_changes_rounding
      *> rules: [GR-11.9.1-p1, 2014-GR-11.9-p1, GR-11.9.4-1,
      *>    2014-GR-11.9.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-9]
      *> source-format: fixed
      *>---
      *> §2014:11.9 p1: "The OPTIONS paragraph specifies information for
      *> use by the compiler in generating executable code for a source
      *> unit."
      *> The first program has an OPTIONS paragraph that sets the
      *> rounding mode of ROUNDED to truncation, and the second has
      *> none, so nearest-away-from-zero applies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11BGBQE.
       OPTIONS.
           DEFAULT ROUNDED MODE IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N ROUNDED = 2.7
           DISPLAY N
           CALL "W11BGBQE2"
           STOP RUN.
       END PROGRAM W11BGBQE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11BGBQE2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N ROUNDED = 2.7
           DISPLAY N
           GOBACK.
       END PROGRAM W11BGBQE2.
