      *>--- conformance-case
      *> id: 2002-SR-8_4_5_10-p1-control
      *> rules: [2002-SR-8.4.5.10-p1, SR-8.4.6.11-p1,
      *>    2014-SR-8.4.5.10-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_5_10-p1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. CNT INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL PIC 9 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS CNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNT
                 PROPERTY VAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CNT.
       PROCEDURE DIVISION.
           INVOKE CNT "NEW" RETURNING OBJ
           MOVE 7 TO VAL OF OBJ
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP.
