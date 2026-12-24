      *>--- conformance-case
      *> id: 2002-SR-14_8_29_2-1-2
      *> rules: [2002-SR-14.8.29.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.2 SR1: the INTO phrase may be specified a) "If
      *> no record description entry or only one record description
      *> is subordinate to the file description entry, or" b) if the
      *> item and all record-names "describe an alphanumeric group
      *> item or an elementary item of category alphanumeric or
      *> category national." F1 has no record description entry:
      *> WRITE FILE writes the literal and READ INTO gives it to the
      *> item. The record of F2 and the item of its READ are of
      *> category national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDINTO2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rdinto4.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "rdinto5.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1
           RECORD CONTAINS 4 CHARACTERS.
       FD F2.
       01 F2-N PIC N(3).
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       01 W-N PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           WRITE FILE F1 FROM "WXYZ"
           CLOSE F1
           OPEN INPUT F1
           READ F1 INTO W-X AT END DISPLAY "F1 AT END" END-READ
           CLOSE F1
           DISPLAY "NO RECORD DESCRIPTION " W-X
           OPEN OUTPUT F2
           MOVE N"ABC" TO F2-N
           WRITE F2-N
           CLOSE F2
           OPEN INPUT F2
           READ F2 INTO W-N AT END DISPLAY "F2 AT END" END-READ
           IF W-N = N"ABC"
               DISPLAY "NATIONAL OK"
           ELSE
               DISPLAY "NATIONAL WRONG"
           END-IF
           CLOSE F2
           STOP RUN.
