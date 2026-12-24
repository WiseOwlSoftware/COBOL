      *>--- conformance-case
      *> id: suite14-function-pointer-argument-class
      *> rules: [2014-SR-8.4.2.2.2-9, 2014-SR-8.4.2.2.2-13,
      *>    SR-8.4.3.2.3-9, SR-8.4.3.2.3-13]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_function_pointer_argument_control
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.2.2 SR13 (§2023:8.4.3.2.3 SR13): with
      *> function-pointer-name-1, the rules of conformance of
      *> §2014:14.8 apply. The marked argument is PIC X(4) and its
      *> formal parameter, passed by reference, is PIC 9(4).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FW46CCE5C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC 9(4).
       01  L-B PIC X(2).
       01  L-R PIC X(6).
       PROCEDURE DIVISION USING L-A OPTIONAL L-B RETURNING L-R.
           MOVE L-A TO L-R
           IF L-B IS OMITTED
               MOVE "--" TO L-R (5:2)
           ELSE
               MOVE L-B TO L-R (5:2)
           END-IF
           GOBACK.
       END FUNCTION FW46CCE5C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W46CCE5C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FW46CCE5C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FP USAGE FUNCTION-POINTER TO FW46CCE5C.
       01  W4 PIC 9(4) VALUE 42.
       01  X4 PIC X(4) VALUE "0042".
       01  X2 PIC X(2) VALUE "OK".
       01  R PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           SET FP TO ADDRESS OF FUNCTION FW46CCE5C
<<         MOVE FP (X4 X2) TO R
           DISPLAY R
           MOVE FP (W4 OMITTED) TO R
           DISPLAY R
           MOVE X4 TO R
           STOP RUN.
       END PROGRAM W46CCE5C.
