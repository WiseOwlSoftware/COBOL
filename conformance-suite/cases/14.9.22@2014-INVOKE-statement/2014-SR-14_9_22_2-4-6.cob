      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-4-6
      *> rules: [2014-SR-14.9.22.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.22.2 SR4 (INVOKE statement). A refusal: the rule
      *> forbids line 56 of the program below, and WiseOwl refuses it at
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
       IDENTIFICATION DIVISION.
       METHOD-ID. OGO.
       PROCEDURE DIVISION.
           INVOKE SUPER "IMETH"
           GOBACK.
       END METHOD OGO.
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
       01 O USAGE OBJECT REFERENCE DC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE DC "NEW" RETURNING O
           INVOKE O "OGO"
           STOP RUN.
       END PROGRAM DPROG.
