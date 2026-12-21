      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_2-1-2
      *> rules: [2002-SR-14.7.1.2.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.2 SR1 (Elementary items). A refusal: the rule
      *> forbids line 29 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0828 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           IF P = SELF
               DISPLAY "SAME"
           ELSE
               DISPLAY "OTHER"
           END-IF.
       END METHOD M.
       IDENTIFICATION DIVISION.
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C.
       PROCEDURE DIVISION.
           SET O TO SELF
           INVOKE SELF "M" USING BY CONTENT O.
       END METHOD N.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W USAGE OBJECT REFERENCE C ONLY.
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING W
           INVOKE W "N"
           STOP RUN.
       END PROGRAM MAINP.
