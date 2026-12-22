      *>--- conformance-case
      *> id: 2014-SR-14_9_27_2-5-after
      *> rules: [2014-SR-14.9.27.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R6523.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GA PIC 9 VALUE 2.
       01 T.
          05 E PIC 9 OCCURS 3 INDEXED BY IX.
       01 V PIC 9V9 VALUE 1.
       01 N PIC 9 VALUE 2.
       01 I PIC 99.
       01 M PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 1
                   AFTER IX FROM 0 BY 1 UNTIL IX > 1
               CONTINUE
           END-PERFORM
           STOP RUN.
