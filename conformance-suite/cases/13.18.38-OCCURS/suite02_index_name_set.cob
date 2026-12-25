      *>--- conformance-case
      *> id: suite02_index_name_set
      *> rules: [2002-GR-13.16.36.3-2, 2014-GR-13.18.38.3-2,
      *>    GR-13.18.38.4-2, 2002-SR-14.8.27.2-5, 2014-SR-14.9.27.2-5,
      *>    SR-14.9.28.3-4, 2014-GR-14.9.34.3-3, 2002-GR-14.8.34.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR2: the SET statement, the SEARCH
      *> statement and the PERFORM VARYING statement modify an
      *> index. SET gives IX the occurrence number 2, SEARCH leaves
      *> it at 3, where the condition is true, and PERFORM VARYING
      *> leaves it at 1 again. A compiler in which one of them does
      *> not modify the index prints another element. The control
      *> of suite02-index-name-as-move-receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02IXS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  T PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO R
           SET IX TO 2
           DISPLAY T (IX)
           SEARCH T VARYING IX
               WHEN T (IX) = "C" DISPLAY "FOUND"
           END-SEARCH
           DISPLAY T (IX)
           PERFORM VARYING IX FROM 3 BY -1 UNTIL IX = 1
               CONTINUE
           END-PERFORM
           DISPLAY T (IX)
           STOP RUN.
