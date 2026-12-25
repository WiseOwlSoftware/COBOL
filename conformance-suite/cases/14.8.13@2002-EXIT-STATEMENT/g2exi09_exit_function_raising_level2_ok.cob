      *>--- conformance-case
      *> id: g2exi09_exit_function_raising_level2_ok
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of g2exi09_exit_function_raising_level2_refused:
      *> the name is of level 3.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2EXI09C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
       P1.
           MOVE "OK" TO R
           IF W = "Y"
               EXIT FUNCTION RAISING EXCEPTION EC-BOUND-SUBSCRIPT
           END-IF.
       END FUNCTION G2EXI09C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXI09CM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2EXI09C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC X(2).
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION G2EXI09C TO E
           DISPLAY E
           GOBACK.
       END PROGRAM G2EXI09CM.
