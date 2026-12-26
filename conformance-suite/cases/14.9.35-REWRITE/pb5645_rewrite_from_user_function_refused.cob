      *>--- conformance-case
      *> id: pb5645_rewrite_from_user_function_refused
      *> rules: [2014-SR-14.9.33.2-8, SR-14.9.35.3-9]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: rewrite_from_user_function_control
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> kb/Work PB5645. §2023:14.9.35.3 SR9 (§2014:14.9.33.2 SR8):
      *> "If identifier-1 references a function and the FILE phrase is
      *> not specified, identifier-1 shall reference an alphanumeric,
      *> boolean, or national function." The function of the marked
      *> statement is a user-defined one of category numeric. At 2002
      *> the rule names an intrinsic function alone (§2002:14.8.33.2
      *> SR9), and g2rw09_from_user_defined_numeric_function is
      *> accepted there. Fails if the rule is applied to intrinsic
      *> functions only.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB5645AN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
       F-P.
           MOVE 42 TO RES
           GOBACK.
       END FUNCTION PB5645AN.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB5645AX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RES PIC X(3).
       PROCEDURE DIVISION RETURNING RES.
       F-P.
           MOVE "BBB" TO RES
           GOBACK.
       END FUNCTION PB5645AX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5645A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB5645AN
           FUNCTION PB5645AX.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5645A.DAT"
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
           REWRITE FILE F FROM PB5645AX
           READ F AT END DISPLAY "NONE" END-READ
<<         REWRITE R FROM PB5645AN
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "NONE" END-READ
           DISPLAY "FILE PHRASE " R
           READ F AT END DISPLAY "NONE" END-READ
           DISPLAY "RECORD-NAME " R
           CLOSE F
           STOP RUN.
       END PROGRAM PB5645A.
