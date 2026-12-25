      *>--- conformance-case
      *> id: national-of-with-a-numeric-edited-substitute-control
      *> rules: [AR-15.66.3-2, 2014-AR-15.61.2-2,
      *>    2002-AR-15.53.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of national-of-with-a-numeric-edited-substitute:
      *> the picture of SUBST is N, so its category is national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10NATC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SUBST PIC N USAGE NATIONAL.
       01  N PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO SUBST
             MOVE FUNCTION NATIONAL-OF ("ABC" SUBST) TO N
           IF N = N"ABC" DISPLAY "ABC" ELSE DISPLAY "OTHER" END-IF
           STOP RUN.
