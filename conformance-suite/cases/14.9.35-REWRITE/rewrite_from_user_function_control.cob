      *>--- conformance-case
      *> id: rewrite_from_user_function_control
      *> rules: [2014-SR-14.9.33.2-7, SR-14.9.35.3-8,
      *>    2014-SR-14.9.33.2-8, SR-14.9.35.3-9]
      *> accept: {from: 2014}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> The control of
      *> rewrite_file_from_user_numeric_function_refused and
      *> pb5645_rewrite_from_user_function_refused: both REWRITE
      *> statements name the alphanumeric user-defined function, whose
      *> value BBB takes the place of each record.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G7RWCN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
       F-P.
           MOVE 42 TO RES
           GOBACK.
       END FUNCTION G7RWCN.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G7RWCX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RES PIC X(3).
       PROCEDURE DIVISION RETURNING RES.
       F-P.
           MOVE "BBB" TO RES
           GOBACK.
       END FUNCTION G7RWCX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7RWC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G7RWCN
           FUNCTION G7RWCX.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G7RWC.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           WRITE R FROM "AA1"
           WRITE R FROM "AA2"
           CLOSE F
           OPEN I-O F
           READ F AT END DISPLAY "NONE" END-READ
           REWRITE FILE F FROM G7RWCX
           READ F AT END DISPLAY "NONE" END-READ
           REWRITE R FROM G7RWCX
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "NONE" END-READ
           DISPLAY "FILE PHRASE " R
           READ F AT END DISPLAY "NONE" END-READ
           DISPLAY "RECORD-NAME " R
           CLOSE F
           STOP RUN.
       END PROGRAM G7RWC.
