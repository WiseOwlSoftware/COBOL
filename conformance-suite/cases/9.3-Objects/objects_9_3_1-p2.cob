      *>--- conformance-case
      *> id: objects_9_3_1-p2
      *> rules: [GR-9.3.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.3.1 (Objects): a class is the template from which
      *> objects are made.
       IDENTIFICATION DIVISION.
       CLASS-ID. CNTR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9.
       PROCEDURE DIVISION RETURNING N.
           ADD 1 TO F-COUNT
           MOVE F-COUNT TO N
           GOBACK.
       END METHOD BUMP.
       END FACTORY.
       OBJECT.
       END OBJECT.
       END CLASS CNTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPX3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE CNTR.
       01 O2 USAGE OBJECT REFERENCE CNTR.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           INVOKE CNTR "NEW" RETURNING O1
           INVOKE CNTR "NEW" RETURNING O2
           IF O1 = O2
               DISPLAY "SAME"
           ELSE
               DISPLAY "DISTINCT"
           END-IF
           INVOKE CNTR "BUMP" RETURNING N
           INVOKE CNTR "BUMP" RETURNING N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
       END PROGRAM MAINPX3.
