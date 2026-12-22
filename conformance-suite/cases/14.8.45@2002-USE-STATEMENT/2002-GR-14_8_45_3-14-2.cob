      *>--- conformance-case
      *> id: 2002-GR-14_8_45_3-14-2
      *> rules: [2002-GR-14.8.45.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2002-GR-14.8.45.3-14 with a nested raise. Expected values:
      *> 14.8.45.3 GR14: the outer declarative is entered with E1 and
      *> the nested one with E2. 14.5.12.1.4 rule 1 sets the one
      *> run-unit instance (8.4.2.6.3 GR2) to E2 at the nested RAISE
      *> and no rule restores it, so after the CALL it is still E2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS NXEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 USAGE OBJECT REFERENCE NXEXC.
       01 E2 GLOBAL USAGE OBJECT REFERENCE NXEXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION OBJECT NXEXC.
       D-PARA.
           IF EXCEPTION-OBJECT = E1
               DISPLAY "ENTRY E1"
           ELSE
               DISPLAY "ENTRY NOT E1"
           END-IF
           CALL "NXSUB"
           IF EXCEPTION-OBJECT = E2
               DISPLAY "AFTER E2"
           ELSE
               DISPLAY "AFTER NOT E2"
           END-IF.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           INVOKE NXEXC "New" RETURNING E1
           INVOKE NXEXC "New" RETURNING E2
           IF E1 = E2
               DISPLAY "SAME OBJECT"
           END-IF
           RAISE E1
           DISPLAY "RESUMED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXSUB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-SEC SECTION.
           USE AFTER EXCEPTION OBJECT NXEXC.
       S-PARA.
           IF EXCEPTION-OBJECT = E2
               DISPLAY "NESTED E2"
           ELSE
               DISPLAY "NESTED NOT E2"
           END-IF.
       END DECLARATIVES.
       SUB-SEC SECTION.
       SUB-PARA.
           RAISE E2
           EXIT PROGRAM.
       END PROGRAM NXSUB.
       END PROGRAM NXMAIN.
       IDENTIFICATION DIVISION.
       CLASS-ID. NXEXC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS NXEXC.
