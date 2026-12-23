      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-4-2
      *> rules: [2014-SR-14.9.22.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.22.2 SR4 (INVOKE statement). A refusal: the rule
      *> forbids line 50 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0825 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. DB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BF.
       PROCEDURE DIVISION.
           DISPLAY "BF"
           GOBACK.
       END METHOD BF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BI.
       PROCEDURE DIVISION.
           DISPLAY "BI"
           GOBACK.
       END METHOD BI.
       END OBJECT.
       END CLASS DB.
       IDENTIFICATION DIVISION.
       CLASS-ID. DC INHERITS FROM DB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FMETH.
       PROCEDURE DIVISION.
           DISPLAY "FMETH"
           GOBACK.
       END METHOD FMETH.
       IDENTIFICATION DIVISION.
       METHOD-ID. FGO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION.
           SET R TO SELF
           INVOKE R "IMETH"
           GOBACK.
       END METHOD FGO.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. IMETH.
       PROCEDURE DIVISION.
           DISPLAY "IMETH"
           GOBACK.
       END METHOD IMETH.
       END OBJECT.
       END CLASS DC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE DC "FGO"
           STOP RUN.
       END PROGRAM DPROG.
