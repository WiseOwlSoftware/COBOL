      *>--- conformance-case
      *> id: 2014-GR-8_4_2_8_3-4
      *> rules: [2014-GR-8.4.2.8.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.8.3 GR4 (SELF and SUPER). A refusal: the rule
      *> forbids line 58 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0825 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE RMC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE RMC "NEW" RETURNING O.
           INVOKE O "GO-IT".
           STOP RUN.
       END PROGRAM RMI.
       IDENTIFICATION DIVISION.
       CLASS-ID. RMA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "RAN-MA".
       END METHOD MA.
       END OBJECT.
       END CLASS RMA.
       IDENTIFICATION DIVISION.
       CLASS-ID. RMB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "RAN-MB".
       END METHOD MB.
       END OBJECT.
       END CLASS RMB.
       IDENTIFICATION DIVISION.
       CLASS-ID. RMC INHERITS FROM RMA RMB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RMA
           CLASS RMB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MC.
       PROCEDURE DIVISION.
           DISPLAY "RAN-MC".
       END METHOD MC.
       METHOD-ID. GO-IT.
       PROCEDURE DIVISION.
           INVOKE RMA OF SUPER "MB".
       END METHOD GO-IT.
       END OBJECT.
       END CLASS RMC.
