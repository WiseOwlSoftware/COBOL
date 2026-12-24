      *>--- conformance-case
      *> id: pb9161_numeric_edited_content_copied
      *> rules: [GR-14.9.25.4-5, GR-14.9.13.4-3, 2002-GR-14.8.24.3-3,
      *>    2002-GR-14.8.12.3-3, 2014-GR-14.9.24.3-5,
      *>    2014-GR-14.9.12.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The content of a numeric-edited item is characters unless the
      *> item is moved to a numeric or numeric-edited item, which
      *> alone de-edits it. A MOVE of it to two alphanumeric items and
      *> its comparison with a nonnumeric literal in an EVALUATE use
      *> the characters it holds, "007", which are not what the
      *> picture ZZ9 makes of the value 7 (kb/Work PB9161).
      *>
      *> EXPECTED VALUES: both receivers hold 007; the object "  7"
      *> is not equal to the subject, "007" is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9161A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TX PIC X(6) VALUE "AAA007".
       01  T REDEFINES TX.
           05  NT PIC ZZ9 OCCURS 2 TIMES.
       01  I PIC 9 VALUE 2.
       01  A PIC X(3).
       01  B PIC X(3).
       PROCEDURE DIVISION.
       M.
           MOVE NT (I) TO A B.
           DISPLAY A.
           DISPLAY B.
           EVALUATE NT (I)
             WHEN "  7" DISPLAY "EDITED AGAIN"
             WHEN "007" DISPLAY "AS IT STANDS"
             WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE.
           STOP RUN.
