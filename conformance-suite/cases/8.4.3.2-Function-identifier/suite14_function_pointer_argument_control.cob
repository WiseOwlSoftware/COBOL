      *>--- conformance-case
      *> id: suite14_function_pointer_argument_control
      *> rules: [2014-SR-8.4.2.2.2-9, 2014-SR-8.4.2.2.2-13,
      *>    SR-8.4.3.2.3-9, SR-8.4.3.2.3-13, SR-8.4.3.2.3-10,
      *>    2014-SR-8.4.2.2.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of suite14-function-pointer-argument-class and
      *> suite14-function-pointer-omitted. §2014:8.4.2.2.2 SR9 and SR13
      *> (§2023:8.4.3.2.3): the arguments of a function named by a
      *> function-pointer conform to its formal parameters, and OMITTED
      *> corresponds to a parameter with the OPTIONAL phrase.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FW8B76C17.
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
       END FUNCTION FW8B76C17.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W8B76C17.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FW8B76C17.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FP USAGE FUNCTION-POINTER TO FW8B76C17.
       01  W4 PIC 9(4) VALUE 42.
       01  X4 PIC X(4) VALUE "0042".
       01  X2 PIC X(2) VALUE "OK".
       01  R PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           SET FP TO ADDRESS OF FUNCTION FW8B76C17
           MOVE FP (W4 X2) TO R
           DISPLAY R
           MOVE FP (W4 OMITTED) TO R
           DISPLAY R
           MOVE X4 TO R
           STOP RUN.
       END PROGRAM W8B76C17.
