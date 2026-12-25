      *>--- conformance-case
      *> id: g2exi07_exit_method_raising_level2_ok
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of g2exi07_exit_method_raising_level2_refused:
      *> the name is of level 3.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2EXI07C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION USING W.
       P1.
           IF W = "Y"
               EXIT METHOD RAISING EXCEPTION EC-BOUND-SUBSCRIPT
           END-IF
           DISPLAY "OK".
       END METHOD M1.
       END OBJECT.
       END CLASS G2EXI07C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXI07CM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2EXI07C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2EXI07C.
       01 V PIC X VALUE "N".
       PROCEDURE DIVISION.
       M-P.
           INVOKE G2EXI07C "NEW" RETURNING O
           INVOKE O "M1" USING V
           GOBACK.
       END PROGRAM G2EXI07CM.
