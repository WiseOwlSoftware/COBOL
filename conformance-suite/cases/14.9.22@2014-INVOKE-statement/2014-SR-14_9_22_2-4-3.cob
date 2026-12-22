      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-4-3
      *> rules: [2014-SR-14.9.22.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.22.2 SR4 (INVOKE statement). A refusal: the rule
      *> forbids line 46 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0825 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. DI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. XM.
       PROCEDURE DIVISION.
       END METHOD XM.
       END INTERFACE DI.
       IDENTIFICATION DIVISION.
       CLASS-ID. DK2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE DI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS DI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. XM.
       PROCEDURE DIVISION.
           DISPLAY "XM"
           GOBACK.
       END METHOD XM.
       IDENTIFICATION DIVISION.
       METHOD-ID. OTH.
       PROCEDURE DIVISION.
           DISPLAY "OTH"
           GOBACK.
       END METHOD OTH.
       END OBJECT.
       END CLASS DK2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DK2
           INTERFACE DI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE DI.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE DK2 "NEW" RETURNING R
           INVOKE R "OTH"
           STOP RUN.
       END PROGRAM DPROG.
