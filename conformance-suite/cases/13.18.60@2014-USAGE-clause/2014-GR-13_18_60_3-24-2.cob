      *>--- conformance-case
      *> id: 2014-GR-13_18_60_3-24-2
      *> rules: [2014-GR-13.18.60.3-24]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.3 GR24 (USAGE clause). A refusal: the rule
      *> forbids line 28 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1959 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROTA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PROTA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROTB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(9).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PROTB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PROTA
           PROGRAM PROTB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT TYPEDEF USAGE PROGRAM-POINTER TO PROTA.
       01 PP TYPE PPT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PP TO ADDRESS OF PROGRAM "PROTB"
           STOP RUN.
       END PROGRAM PTRPGM.
