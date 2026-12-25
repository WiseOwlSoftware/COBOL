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
      *> §2023:11.9.4 GR1 (§2014:11.9.3 GR1): the clauses "apply to the
      *> source element in which they are specified and to all source
      *> elements contained in that source element". The second program
      *> is not contained in the first. Fails if the clause stays in
      *> force to the end of the compilation group (2 and 2).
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
