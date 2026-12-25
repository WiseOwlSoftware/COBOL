      *>--- conformance-case
      *> id: pb8257_one_storage_area_function_pointer
      *> rules: [GR-14.2.3-8, 2014-GR-14.2.3-8, SR-8.4.3.2.3-2,
      *>    2014-SR-8.4.2.2.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> kb/Work PB8257. §2023:14.2.3 GR8: one storage area for an
      *> argument passed by reference, where the function is activated
      *> through a function-pointer (§2023:8.4.3.2.3 SR4), with and
      *> without the word FUNCTION. One group is passed to both
      *> parameters, so a store through the first is read through the
      *> second.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8257F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X.
          05 X1 PIC X(3).
       01 Z.
          05 Z1 PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING X Z RETURNING Y.
       F-P.
           MOVE "new" TO X1.
           MOVE Z1 TO Y.
           GOBACK.
       END FUNCTION PB8257F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8257P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8257F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO PB8257F.
       01 G1.
          05 PIC X(3) VALUE "old".
       01 G2.
          05 PIC X(3) VALUE "old".
       01 R PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SET FP TO ADDRESS OF FUNCTION PB8257F.
           MOVE FUNCTION FP (G1, G1) TO R.
           DISPLAY "FUNCTION " R " " G1.
           MOVE FP (G2, G2) TO R.
           DISPLAY "NO WORD  " R " " G2.
           STOP RUN.
       END PROGRAM PB8257P.
