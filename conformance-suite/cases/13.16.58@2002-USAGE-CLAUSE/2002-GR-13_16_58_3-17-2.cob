      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-17-2
      *> rules: [2002-GR-13.16.58.3-17]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR17 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBTQ21 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBTQ21.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDRPP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PBTQ21.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO PBTQ21.
       01 WS-N PIC 9(4) VALUE 0042.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01 CPP TYPE PPT.
       PROCEDURE DIVISION.
       MAIN.
           SET CPP TO ADDRESS OF PROGRAM PBTQ21
           CALL CPP USING WS-N
           STOP RUN.
       END PROGRAM CDRPP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBTQ21.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       MAIN.
           DISPLAY "CALLED " L-X.
           GOBACK.
       END PROGRAM PBTQ21.
