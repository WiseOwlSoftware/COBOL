      *>--- conformance-case
      *> id: 2014-SR-8_4_2_2_2-10-2
      *> rules: [2014-SR-8.4.2.2.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.2.2 SR10 (Function-identifier). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1554 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNVN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC S9(4) BINARY.
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-X RETURNING L-R.
           COMPUTE L-R = L-X * 2.
           GOBACK.
       END FUNCTION FNVN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVALA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNVN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO FNVN.
       01 N PIC S9(4) BINARY VALUE 21.
       01 A PIC X(2) VALUE "AB".
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           SET FP TO ADDRESS OF FUNCTION FNVN
           MOVE FUNCTION FP (A) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM PVALA.
