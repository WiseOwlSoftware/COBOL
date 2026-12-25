      *>--- conformance-case
      *> id: 2002-GR-14_8_9_3-2
      *> rules: [2002-GR-14.8.9.3-2, 1985-GR-VIII.4.3.4-2,
      *>    1985-GR-VIII.1.3.4-L2.5]
      *> accept: [85, 2002]
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §2002:14.8.9.3 GR2: in the sequential access mode "the last
      *> input-output statement executed for file-name-1 prior to the
      *> execution of the DELETE statement shall have been a
      *> successfully executed READ statement", and the record "that
      *> was accessed by that READ statement" is removed. The second
      *> record is read, the relative key item is then given the
      *> first record's number, and the DELETE removes the second
      *> one, so ONE and THREE are left. A second DELETE has no READ
      *> before it: status 43 (§2002:9.1.12.6 GR3), shown by the USE
      *> procedure, which ends the run unit because what follows a
      *> critical status is the implementor's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELREAD2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "DELREAD2"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK
               FILE STATUS IS SR.
       DATA DIVISION.
       FILE SECTION.
       FD  R.
       01  RR PIC X(5).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(3) VALUE 0.
       01  SR PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON R.
       R-ERR-P.
           DISPLAY "NO READ BEFORE " SR
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT R
           MOVE "ONE" TO RR
           WRITE RR
           MOVE "TWO" TO RR
           WRITE RR
           MOVE "THREE" TO RR
           WRITE RR
           CLOSE R
           OPEN I-O R
           READ R AT END DISPLAY "EMPTY" END-READ
           READ R AT END DISPLAY "EMPTY" END-READ
           MOVE 1 TO RK
           DELETE R RECORD
           DISPLAY "DELETED " SR
           CLOSE R
           OPEN INPUT R
           READ R AT END DISPLAY "EMPTY" END-READ
           DISPLAY RR
           READ R AT END DISPLAY "EMPTY" END-READ
           DISPLAY RR
           READ R AT END DISPLAY "END" END-READ
           CLOSE R
           OPEN I-O R
           READ R AT END DISPLAY "EMPTY" END-READ
           DELETE R RECORD
           DISPLAY "DELETED " SR
           DELETE R RECORD
           DISPLAY "DELETED AGAIN " SR
           STOP RUN.
