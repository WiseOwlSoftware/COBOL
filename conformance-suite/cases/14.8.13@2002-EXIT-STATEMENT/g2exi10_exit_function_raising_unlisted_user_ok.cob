      *>--- conformance-case
      *> id: g2exi10_exit_function_raising_unlisted_user_ok
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of g2exi10_exit_function_raising_unlisted_user_refused:
      *> the header has the name.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2EXI10C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R
               RAISING EC-USER-N10.
       P1.
           MOVE "OK" TO R
           IF W = "Y"
               EXIT FUNCTION RAISING EXCEPTION EC-USER-N10
           END-IF.
       END FUNCTION G2EXI10C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXI10CM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2EXI10C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC X(2).
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION G2EXI10C TO E
           DISPLAY E
           GOBACK.
       END PROGRAM G2EXI10CM.
