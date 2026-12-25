      *>--- conformance-case
      *> id: 2002-SR-14_8_29_2-1-3
      *> rules: [2002-SR-14.8.29.2-1, 2014-SR-14.9.29.2-1,
      *>    SR-14.9.30.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.2 SR1: the INTO phrase may be specified "If
      *> the data item referenced by identifier-1 and all
      *> record-names associated with file-name-1 describe an
      *> alphanumeric group item or an elementary item of category
      *> alphanumeric or category national." A file with one record
      *> description is allowed by a) whatever its category
      *> (2002-SR-14_8_29_2-1-2), so this file has two, both
      *> elementary and of category national, as is the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDINTO3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rdinto6.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-N PIC N(3).
       01 F1-M PIC N(3).
       WORKING-STORAGE SECTION.
       01 W-N PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE N"ABC" TO F1-N
           WRITE F1-N
           MOVE N"DEF" TO F1-M
           WRITE F1-M
           CLOSE F1
           OPEN INPUT F1
           READ F1 INTO W-N AT END DISPLAY "AT END" END-READ
           IF W-N = N"ABC"
               DISPLAY "FIRST OK"
           ELSE
               DISPLAY "FIRST WRONG"
           END-IF
           READ F1 INTO W-N AT END DISPLAY "AT END" END-READ
           IF W-N = N"DEF"
               DISPLAY "SECOND OK"
           ELSE
               DISPLAY "SECOND WRONG"
           END-IF
           CLOSE F1
           STOP RUN.
