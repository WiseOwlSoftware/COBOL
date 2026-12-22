      *>--- conformance-case
      *> id: pb7830-function-formal-file-status-sort-giving
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." SORT GIVING opens, writes and closes the file, so it
      *> stores the I-O status in the FILE STATUS item, here the formal
      *> L-X.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
       SELECT F ASSIGN TO "f.dat" FILE STATUS IS L-X.
       SELECT H ASSIGN TO "h.dat".
       SELECT S ASSIGN TO "s.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(4).
       FD H.
       01 HR PIC X(4).
       SD S.
       01 SR PIC X(4).
       WORKING-STORAGE SECTION.
       01 W-S PIC X(4) VALUE "WXYZ".
       01 W-N PIC 9(4) VALUE 7.
       LINKAGE SECTION.
       01 L-X PIC XX.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING  L-X RETURNING L-R.
       P1.
       OPEN OUTPUT H WRITE HR FROM W-S CLOSE H
       SORT S ON ASCENDING KEY SR USING H GIVING F
       MOVE "DONE" TO L-R
       GOBACK.
       END FUNCTION PB7830F05.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC XX VALUE "QQ".
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MOVE FUNCTION PB7830F05(A) TO R
       DISPLAY "A=[" A "]"
       DISPLAY R
       STOP RUN.
       END PROGRAM PB7830M05.
