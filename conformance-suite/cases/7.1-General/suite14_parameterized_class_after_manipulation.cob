      *>--- conformance-case
      *> id: suite14_parameterized_class_after_manipulation
      *> rules: [GR-7.1-p7, 2014-GR-7.1-p7, 2002-GR-7-p7]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:7.1 p7: "except that it occurs after the text
      *> manipulation stage of processing"
      *> The text of the parameterized class is selected by the value
      *> the compilation variable has at the class. The variable has
      *> another value where the class is expanded, and the expansion
      *> does not select again.
       >>DEFINE V AS 1
       IDENTIFICATION DIVISION.
       CLASS-ID. W17HFMRBK INHERITS FROM BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
       >>IF V = 1
           DISPLAY "AT THE CLASS".
       >>ELSE
           DISPLAY "AT THE EXPANSION".
       >>END-IF
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS W17HFMRBK.
       IDENTIFICATION DIVISION.
       CLASS-ID. W17HFMRBY INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS W17HFMRBY.
       >>DEFINE V AS 2 OVERRIDE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W17HFMRB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W17HFMRBK
           CLASS W17HFMRBY
           CLASS W17HFMRBX EXPANDS W17HFMRBK USING W17HFMRBY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W17HFMRBX.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W17HFMRBX "NEW" RETURNING O
           INVOKE O "SHOW-IT"
           STOP RUN.
       END PROGRAM W17HFMRB.
