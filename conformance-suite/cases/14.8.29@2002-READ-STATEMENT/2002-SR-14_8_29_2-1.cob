      *>--- conformance-case
      *> id: 2002-SR-14_8_29_2-1
      *> rules: [2002-SR-14.8.29.2-1, 2002-SR-14.8.29.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.2 SR1: the INTO phrase may be specified "a) If
      *> no record description entry or only one record description
      *> is subordinate to the file description entry", here F1 with
      *> one record and a numeric receiver; "or b) If the data item
      *> referenced by identifier-1 and all record-names associated
      *> with file-name-1 describe an alphanumeric group item or an
      *> elementary item of category alphanumeric or category
      *> national", here F2 with a group and an elementary record and
      *> a group, then an elementary, receiver. SR3: a strongly-typed
      *> receiver is read from a file whose one record is of the same
      *> type, here F3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rdinto1.dat".
           SELECT F2 ASSIGN TO "rdinto2.dat".
           SELECT F3 ASSIGN TO "rdinto3.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC 9(4).
       FD F2.
       01 F2-A.
          05 F2-A1 PIC X(2).
          05 F2-A2 PIC X(2).
       01 F2-B PIC X(4).
       FD F3.
       01 F3-R TYPE T.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 T-1 PIC X(3).
          05 T-2 PIC X(3).
       01 W-N PIC 9(6).
       01 W-E PIC Z(5)9.
       01 W-G.
          05 W-G1 PIC X(3).
          05 W-G2 PIC X(3).
       01 W-X PIC X(3).
       01 W-T TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE 42 TO F1-R
           WRITE F1-R
           CLOSE F1
           OPEN INPUT F1
           READ F1 INTO W-N AT END DISPLAY "F1 AT END" END-READ
           CLOSE F1
           MOVE W-N TO W-E
           DISPLAY "ONE RECORD " W-E
           OPEN OUTPUT F2
           MOVE "WXYZ" TO F2-B
           WRITE F2-B
           MOVE "12" TO F2-A1
           MOVE "34" TO F2-A2
           WRITE F2-A
           CLOSE F2
           OPEN INPUT F2
           READ F2 INTO W-G AT END DISPLAY "F2 AT END" END-READ
           DISPLAY "GROUP [" W-G1 "][" W-G2 "]"
           READ F2 INTO W-X AT END DISPLAY "F2 AT END" END-READ
           DISPLAY "ELEMENTARY [" W-X "]"
           CLOSE F2
           OPEN OUTPUT F3
           MOVE "abc" TO T-1 OF F3-R
           MOVE "def" TO T-2 OF F3-R
           WRITE F3-R
           CLOSE F3
           OPEN INPUT F3
           READ F3 INTO W-T AT END DISPLAY "F3 AT END" END-READ
           CLOSE F3
           DISPLAY "STRONG " T-1 OF W-T " " T-2 OF W-T
           STOP RUN.
