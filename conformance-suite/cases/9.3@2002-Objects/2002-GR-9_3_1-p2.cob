      *>--- conformance-case
      *> id: 2002-GR-9_3_1-p2
      *> rules: [2002-GR-9.3.1-p2, 2014-GR-9.3.1-p2, 2014-GR-10.3-p3, 2002-GR-10.2-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.3.1 p2 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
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
       PROGRAM-ID. MAINP.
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
       END PROGRAM MAINP.
