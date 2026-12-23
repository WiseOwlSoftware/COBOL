      *>--- conformance-case
      *> id: GR-14_6_5-p1-function
      *> rules: [GR-14.6.5-p1, GR-14.6.5-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.5 (GR-14.6.5-p1): "The result of the execution of
      *> a program, function, or method that specifies a RETURNING
      *> phrase in its ..."
      *> Each function-identifier takes the value its own activation
      *> returns: another delivery prints another character.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. NEXTV-F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO CNT
           MOVE CNT TO R
           GOBACK.
       END FUNCTION NEXTV-F2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ITEMID-F2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION NEXTV-F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC X(5) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO ELEM(1)
           MOVE "FGHIJ" TO ELEM(2)
           MOVE "KLMNO" TO ELEM(3)
           DISPLAY ELEM(FUNCTION NEXTV-F2)(FUNCTION NEXTV-F2:1)
           STOP RUN.
       END PROGRAM ITEMID-F2.
