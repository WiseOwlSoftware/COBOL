      *>--- conformance-case
      *> id: rewrite_file_from_user_numeric_function_refused
      *> rules: [2014-SR-14.9.33.2-7, SR-14.9.35.3-8]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: rewrite_from_user_function_control
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:14.9.35.3 SR8 (§2014:14.9.33.2 SR7): "If identifier-1
      *> references a function and the FILE phrase is specified,
      *> identifier-1 shall reference an alphanumeric or national
      *> function." The function of the marked statement is a
      *> user-defined one of category numeric. At 2002 the rule names
      *> an intrinsic function alone, and
      *> rewrite_file_from_user_numeric_function is accepted there.
      *> Fails if the rule is applied to intrinsic functions only.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G7RWFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
       F-P.
           MOVE 42 TO RES
           GOBACK.
       END FUNCTION G7RWFN.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G7RWFX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RES PIC X(3).
       PROCEDURE DIVISION RETURNING RES.
       F-P.
           MOVE "BBB" TO RES
           GOBACK.
       END FUNCTION G7RWFX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7RWF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G7RWFN
           FUNCTION G7RWFX.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G7RWF.DAT"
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
<<         REWRITE FILE F FROM G7RWFN
           READ F AT END DISPLAY "NONE" END-READ
           REWRITE R FROM G7RWFX
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "NONE" END-READ
           DISPLAY "FILE PHRASE " R
           READ F AT END DISPLAY "NONE" END-READ
           DISPLAY "RECORD-NAME " R
           CLOSE F
           STOP RUN.
       END PROGRAM G7RWF.
