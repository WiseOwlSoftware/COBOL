      *>--- conformance-case
      *> id: function-pointer-by-value-alphanumeric-argument
      *> rules: [SR-8.4.3.2.3-10, 2014-SR-8.4.2.2.2-10]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: function-pointer-by-value-alphanumeric-argument-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR10, §2014:8.4.2.2.2 SR10: "If
      *> function-prototype-name-1 or function-pointer-name-1 is
      *> specified and the formal parameter corresponding to argument-1
      *> is specified with a BY VALUE phrase, argument-1 shall be of
      *> class numeric, object, or pointer." The function-pointer FP
      *> activates PTRVALF, whose parameter is BY VALUE, and X is of
      *> class alphanumeric.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PTRVALF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC 9(3).
       01  R PIC X(3).
       PROCEDURE DIVISION USING BY VALUE A RETURNING R.
       P1.
           MOVE A TO R
           GOBACK.
       END FUNCTION PTRVALF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRVALM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PTRVALF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FP USAGE FUNCTION-POINTER TO PTRVALF.
       01  X PIC X(3) VALUE "123".
       01  N PIC 9(3) VALUE 456.
       01  W PIC X(3).
       PROCEDURE DIVISION.
       P1.
           SET FP TO ADDRESS OF FUNCTION PTRVALF
<<         MOVE FUNCTION FP (X) TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM PTRVALM.
