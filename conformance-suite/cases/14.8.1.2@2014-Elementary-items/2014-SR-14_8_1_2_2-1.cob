      *>--- conformance-case
      *> id: 2014-SR-14_8_1_2_2-1
      *> rules: [2014-SR-14.8.1.2.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.8.1.2.2 SR1 (Elementary items). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0828 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-14.8.1.2.2-1: by content to an ACTIVE-CLASS
      *> formal, invocation through a class reference is refused
       IDENTIFICATION DIVISION.
       CLASS-ID. K INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DOWORK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 OA USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 OC USAGE OBJECT REFERENCE K.
       PROCEDURE DIVISION.
           SET OA TO SELF
           SET OC TO SELF
           INVOKE OC "SHOWIT" USING BY CONTENT OA.
       END METHOD DOWORK.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING LK.
           IF LK = SELF DISPLAY "SAME"
           ELSE DISPLAY "DIFF".
       END METHOD SHOWIT.
       END OBJECT.
       END CLASS K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACTINV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE K.
       PROCEDURE DIVISION.
           INVOKE K "NEW" RETURNING O
           INVOKE O "DOWORK"
           STOP RUN.
       END PROGRAM ACTINV.
