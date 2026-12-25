      *>--- conformance-case
      *> id: returning-any-length-receiver-fixed-sender-ok
      *> rules: [2002-SR-14.7.2.2-L3.4, 2014-SR-14.8.2.2-L3.4,
      *>    GR-14.8.3.3-L3.4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of returning-any-length-receiver-fixed-sender:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANYL1-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RANYL1K-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "RANYL1C-C" AS NESTED USING A1
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANYL1C-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE RANYL1K-C.
       LINKAGE SECTION.
       01 AL PIC X.
       PROCEDURE DIVISION USING AL.
       C-P.
           INVOKE RANYL1K-C "NEW" RETURNING O
           INVOKE O "GETC" RETURNING AL
           GOBACK.
       END PROGRAM RANYL1C-C.
       END PROGRAM RANYL1-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. RANYL1K-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
           MOVE "B" TO R.
       END METHOD GETC.
       END OBJECT.
       END CLASS RANYL1K-C.
