      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-12-4
      *> rules: [2014-SR-14.9.22.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.22.2 SR12 (INVOKE statement). A refusal: the rule
      *> forbids line 47 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2453 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. DK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKEB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING LB.
           DISPLAY "TAKEB"
           GOBACK.
       END METHOD TAKEB.
       IDENTIFICATION DIVISION.
       METHOD-ID. GIVEB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING LR.
           MOVE B"10101010" TO LR
           GOBACK.
       END METHOD GIVEB.
       END OBJECT.
       END CLASS DK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE DK.
       01 I PIC 9 VALUE 2.
       01 G.
          05 BT PIC 1(8) USAGE BIT OCCURS 4.
       01 H.
          05 BL PIC 1(32) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE DK "NEW" RETURNING O
           INVOKE O "GIVEB" RETURNING BT(I)
           STOP RUN.
       END PROGRAM DPROG.
