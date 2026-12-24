      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-2-2
      *> rules: [2014-SR-12.3.7.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR2 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021S AS "S021SX" IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM S021S.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S021I AS "S021IX".
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE S021I.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE S021I AS "S021IX".
       OBJECT. IMPLEMENTS S021I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC X(3) VALUE "BAL" PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SPK".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS S021C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S021C
           INTERFACE TALKY AS N"S021IX"
           PROPERTY AMT AS N"BAL"
           PROGRAM SUBP AS N"S021SX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S021C.
       01 T USAGE OBJECT REFERENCE TALKY.
       PROCEDURE DIVISION.
           INVOKE S021C "NEW" RETURNING O
           SET T TO O
           INVOKE T "SPEAK"
           DISPLAY AMT OF O
           CALL SUBP
           STOP RUN.
       END PROGRAM S021N1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021S AS "S021SX".
       PROCEDURE DIVISION.
           DISPLAY "SUB".
       END PROGRAM S021S.
