      *>--- conformance-case
      *> id: 2002-GR-9_3_12-p4
      *> rules: [2002-GR-9.3.12-p4, 2014-FMT-12.3.7.1, 2002-FMT-12.2.7.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:9.3.12 p4 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Settled ruling
      *> (8.3.1.1.1): two REPOSITORY entries AS "IntBox" in one
      *> compilation group define one class twice. Different actual
      *> parameters: not the same class instance; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Elem INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS Elem.

       IDENTIFICATION DIVISION.
       CLASS-ID. Elem2 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS Elem2.

       IDENTIFICATION DIVISION.
       CLASS-ID. Box INHERITS BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Bump AS "Bump".
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(4).
       PROCEDURE DIVISION RETURNING RES.
           ADD 1 TO CNT
           MOVE CNT TO RES
           EXIT METHOD.
       END METHOD Bump.
       END FACTORY.
       END CLASS Box.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Elem
           CLASS Elem2
           CLASS Box
           CLASS IntBox AS "IntBox" EXPANDS Box USING Elem
           CLASS AltBox AS "AltBox" EXPANDS Box USING Elem2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       01 NE PIC Z(3)9.
       PROCEDURE DIVISION.
           INVOKE IntBox "Bump" RETURNING N
           MOVE N TO NE
           DISPLAY "I " NE
           INVOKE AltBox "Bump" RETURNING N
           MOVE N TO NE
           DISPLAY "A " NE
           INVOKE IntBox "Bump" RETURNING N
           MOVE N TO NE
           DISPLAY "I " NE
           STOP RUN.
       END PROGRAM MAINP.
