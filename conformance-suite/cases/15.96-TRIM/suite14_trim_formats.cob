      *>--- conformance-case
      *> id: suite14_trim_formats
      *> rules: [2014-FMT-15.89.1, FMT-15.96.2, 2014-RV-15.89.3-1,
      *>    2014-RV-15.89.3-2, 2014-RV-15.89.3-3, RV-15.6-T21.90]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.89.3 RV1: "beginning from the leftmost character
      *> position that does not contain a space character through the
      *> rightmost character position"
      *> §2014:15.89.3 RV2: "through the rightmost character position
      *> that does not contain a space character"
      *> The three forms of the format: neither word, LEADING and
      *> TRAILING, over an item with two spaces at each end and one
      *> inside. A compiler that takes one word for the other, or trims
      *> the inner space, prints another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W15OT17T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(7) VALUE "  a b  ".
       01 T PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION TRIM(X) TO T
           DISPLAY "[" T "]"
           MOVE SPACES TO T
           STRING "[" FUNCTION TRIM(X LEADING) "]"
               DELIMITED BY SIZE INTO T
           DISPLAY T
           MOVE SPACES TO T
           STRING "[" FUNCTION TRIM(X TRAILING) "]"
               DELIMITED BY SIZE INTO T
           DISPLAY T
           STOP RUN.
