      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-13
      *> rules: [2014-SR-14.9.22.2-13, 2002-SR-14.8.22.2-13,
      *>    SR-14.9.23.3-13]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_22_2-13-control
      *>---
      *> §2014:14.9.22.2 SR13 (INVOKE statement). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2728 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. DA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS DA.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 TA USAGE OBJECT REFERENCE ACTIVE-CLASS.
          05 TX PIC X(3).
       01 V TYPEDEF STRONG.
          05 VX PIC X(3).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 G TYPE T.
       01 P TYPE V.
       PROCEDURE DIVISION.
<<         INVOKE SELF "GIVEG" RETURNING G
           DISPLAY "DONE"
           GOBACK.
       END METHOD RUNIT.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKEG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG TYPE T.
       PROCEDURE DIVISION USING LG.
           GOBACK.
       END METHOD TAKEG.
       IDENTIFICATION DIVISION.
       METHOD-ID. GIVEG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RG TYPE T.
       PROCEDURE DIVISION RETURNING RG.
           GOBACK.
       END METHOD GIVEG.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKEV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV TYPE V.
       PROCEDURE DIVISION USING LV.
           GOBACK.
       END METHOD TAKEV.
       IDENTIFICATION DIVISION.
       METHOD-ID. GIVEV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RV TYPE V.
       PROCEDURE DIVISION RETURNING RV.
           GOBACK.
       END METHOD GIVEV.
       END OBJECT.
       END CLASS DA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE DA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE DA "NEW" RETURNING O
           INVOKE O "RUNIT"
           STOP RUN.
       END PROGRAM DPROG.
