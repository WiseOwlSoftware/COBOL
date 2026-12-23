      *>--- conformance-case
      *> id: 2014-GR-13_18_60_3-24
      *> rules: [2014-GR-13.18.60.3-24]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.3 GR24 (USAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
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
       01 L-Y PIC 9(4).
       PROCEDURE DIVISION USING L-Y.
       END PROGRAM PROTB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRSIG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PROTA
           PROGRAM PROTB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTA TYPEDEF USAGE PROGRAM-POINTER TO PROTA.
       01 PTB TYPEDEF USAGE PROGRAM-POINTER TO PROTB.
       01 PA TYPE PTA.
       01 PB TYPE PTB.
       01 N PIC 9(4) VALUE 42.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PA TO ADDRESS OF PROGRAM PROTB
           CALL PA USING N
           SET PB TO PA
           CALL PB USING N
           SET PA TO ADDRESS OF PROGRAM PROTA
           CALL PA USING N
           STOP RUN.
       END PROGRAM PTRSIG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROTA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       MAIN-PARA.
           IF L-X = 42
               DISPLAY "IN PROTA"
           END-IF
           GOBACK.
       END PROGRAM PROTA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROTB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Y PIC 9(4).
       PROCEDURE DIVISION USING L-Y.
       MAIN-PARA.
           IF L-Y = 42
               DISPLAY "IN PROTB"
           END-IF
           GOBACK.
       END PROGRAM PROTB.
