      *>--- conformance-case
      *> id: 2014-GR-8_4_2_8_3-4
      *> rules: [2014-GR-8.4.2.8.3-4]
      *> accept: [2014]
      *> requires: [A.3-46, A.4.10, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.8.3 GR4: "If class-name-1 is specified, the search
      *> for the method shall include only those methods defined for
      *> class-name-1." MB is a method of RMB, which RMC inherits, so
      *> the INVOKE statement is legal (§2014:14.9.22.2 SR4i). RMA has
      *> no MB, so the method is not found and the EC-OO-METHOD
      *> exception condition is set to exist (§2014:14.9.22.3 GR7b).
      *> Fails if RMA is searched first and RMB after it, or if RMC's
      *> own MB, which SUPER ignores (GR3), is executed.
        >>TURN EC-OO-METHOD CHECKING ON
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
       METHOD-ID. MB OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "RAN-OWN-MB".
       END METHOD MB.
       METHOD-ID. GO-IT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "NOT FOUND".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE RMB OF SUPER "MB".
           INVOKE RMA OF SUPER "MB".
           INVOKE RMA OF SUPER "MA".
       END METHOD GO-IT.
       END OBJECT.
       END CLASS RMC.
