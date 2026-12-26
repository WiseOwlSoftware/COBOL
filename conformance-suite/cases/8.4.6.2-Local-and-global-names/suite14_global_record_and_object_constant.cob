      *>--- conformance-case
      *> id: suite14_global_record_and_object_constant
      *> rules: [2002-GR-8.4.5.1.1-p1, 2014-GR-8.4.5.1.1-p1,
      *>    GR-8.4.6.2.2-p1, GR-8.3.2.2.6-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.4.5.1.1 (§2002:8.4.5.1.1, §2023:8.4.6.2.2): a
      *> record-name described with a GLOBAL clause is a global name,
      *> and a constant-name declared in a source element for an object
      *> definition, "whether factory or instance, is a global name".
      *> The record FR is global and its file is not; the contained
      *> program stores into FR and into its subordinate FK. The
      *> methods use the constants of the factory definition and of the
      *> instance definition, in which they are contained.
       IDENTIFICATION DIVISION.
       CLASS-ID. KW3A59570 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FC CONSTANT AS "FACTORY".
       PROCEDURE DIVISION.
       METHOD-ID. SF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY FC.
       END METHOD SF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OC CONSTANT AS "INSTANCE".
       PROCEDURE DIVISION.
       METHOD-ID. SO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY OC.
       END METHOD SO.
       END OBJECT.
       END CLASS KW3A59570.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W3A59570.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KW3A59570.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "w14gr.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR GLOBAL.
           02  FK PIC X.
           02  FV PIC X(3).
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE KW3A59570.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE SPACES TO FR
           CALL "IW3A59570"
           WRITE FR
           CLOSE F
           OPEN INPUT F
           READ F
               AT END DISPLAY "AT END"
           END-READ
           DISPLAY FR
           CLOSE F
           INVOKE KW3A59570 "SF"
           INVOKE KW3A59570 "NEW" RETURNING O
           INVOKE O "SO"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IW3A59570.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "1234" TO FR
           MOVE "K" TO FK
           GOBACK.
       END PROGRAM IW3A59570.
       END PROGRAM W3A59570.
