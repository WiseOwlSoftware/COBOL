      *>--- conformance-case
      *> id: SR-14_8_3_2-p4-short-control
      *> rules: [SR-14.8.3.2-p4, 2014-SR-14.8.2.1-p4,
      *>    2002-SR-14.7.2.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of SR-14_8_3_2-p4-short: A has 7 characters, the
      *> maximum length of L. The characters after the fourth are not
      *> shown: no occurrence of LT holds them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETODBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(7).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "RETODBCS" AS NESTED RETURNING A
           DISPLAY A (1:4)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETODBCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       LINKAGE SECTION.
       01  L.
           05  L1 PIC X(2).
           05  LT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE 2 TO N
           MOVE "abcd" TO L
           GOBACK.
       END PROGRAM RETODBCS.
       END PROGRAM RETODBC.
