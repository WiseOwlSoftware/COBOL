      *>--- conformance-case
      *> id: GR-9_3_8_2_3-p2
      *> rules: [GR-9.3.8.2.3-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.3.8.2.3 (Conformance for object orientation). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2023 new-07
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CB
           INTERFACE IA
           INTERFACE IB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W USAGE OBJECT REFERENCE IB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IB-SEC SECTION.
           USE AFTER EXCEPTION OBJECT IB.
       IB-P.
           DISPLAY "HANDLED IB".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           CALL "RAISER".
           DISPLAY "AFTER".
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CB
           INTERFACE IA
           INTERFACE IB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE IB.
       PROCEDURE DIVISION RAISING IA.
       MAIN-P.
           INVOKE CB "NEW" RETURNING F.
           GOBACK RAISING F.
       END PROGRAM RAISER.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IA.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE IA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IB.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       METHOD-ID. PONG.
       PROCEDURE DIVISION.
       END METHOD PONG.
       END INTERFACE IB.
       IDENTIFICATION DIVISION.
       CLASS-ID. CB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IB.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS IB.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
           GOBACK.
       END METHOD PING.
       METHOD-ID. PONG.
       PROCEDURE DIVISION.
           GOBACK.
       END METHOD PONG.
       END OBJECT.
       END CLASS CB.
