      *>--- conformance-case
      *> id: 2014-SR-8_4_2_8_2-4
      *> rules: [2014-SR-8.4.2.8.2-4, SR-8.4.3.8.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-8_4_2_8_2-4-control
      *>---
      *> §2014:8.4.2.8.2 SR4 (SELF and SUPER). A refusal: the rule
      *> forbids line 48 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2777 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9GP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S9GPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S9GPC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE S9GPC "NEW" RETURNING O.
           INVOKE O "GO-IT".
           STOP RUN.
       END PROGRAM S9GP.
       IDENTIFICATION DIVISION.
       CLASS-ID. S9GPA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "A-HELLO".
       END METHOD HELLO.
       END OBJECT.
       END CLASS S9GPA.
       IDENTIFICATION DIVISION.
       CLASS-ID. S9GPB INHERITS FROM S9GPA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S9GPA.
       END CLASS S9GPB.
       IDENTIFICATION DIVISION.
       CLASS-ID. S9GPC INHERITS FROM S9GPB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S9GPA
           CLASS S9GPB.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GO-IT.
       PROCEDURE DIVISION.
<<         INVOKE S9GPA OF SUPER "HELLO".
       END METHOD GO-IT.
       END OBJECT.
       END CLASS S9GPC.
