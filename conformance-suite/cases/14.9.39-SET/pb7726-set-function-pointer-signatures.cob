      *>--- conformance-case
      *> id: pb7726-set-function-pointer-signatures
      *> rules: [SR-14.9.39.3-20]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A function-pointer is SET only from a function-pointer of its
      *> own signature (§2014:14.9.35.2 SR20, §2023:14.9.39.3 SR20; the
      *> sender ADDRESS OF FUNCTION is §2014:8.4.2.12, §2023:8.4.3.12).
      *> Each SET breaks the rule its own way. (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7726F1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R.
       END FUNCTION PB7726F1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7726F2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE A TO R.
       END FUNCTION PB7726F2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7726F1
           FUNCTION PB7726F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE FUNCTION-POINTER PB7726F1.
       01 Q USAGE FUNCTION-POINTER PB7726F2.
       01 D USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO D.
           SET P TO ADDRESS OF FUNCTION PB7726F2.
           SET P Q TO ADDRESS OF FUNCTION PB7726F1.
           SET P TO Q.
           STOP RUN.
       END PROGRAM PB7726CL.
