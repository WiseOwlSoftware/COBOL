      *>--- conformance-case
      *> id: same_as_below_an_inner_group_without_the_record_type
      *> rules: [SR-13.18.49.3-4, 2014-SR-13.18.49.2-4,
      *>    2002-SR-13.16.47.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of same-as-below-an-inner-group-of-the-record: X
      *> has no TYPE clause, so B is described as X is, by PIC X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEINNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05  A PIC X.
           05  H.
               10  B SAME AS X.
       01  X PIC X.
       01  Y TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "PQ" TO Y
           DISPLAY "[" H OF Y "]"
           STOP RUN.
