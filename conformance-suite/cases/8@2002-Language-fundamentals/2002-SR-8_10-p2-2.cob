      *>--- conformance-case
      *> id: 2002-SR-8_10-p2-2
      *> rules: [2002-SR-8.10-p2, 2014-SR-8.10-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 p2 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EC-USER-OVR PIC X(5) VALUE "HELLO".
       01 EC-SIZE-ZERO-DIVIDE PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-OVR.
       D1P.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
       >>TURN EC-USER-OVR CHECKING ON
           DISPLAY EC-USER-OVR " " EC-SIZE-ZERO-DIVIDE
           RAISE EXCEPTION EC-USER-OVR
           DISPLAY "AFTER-RAISE"
           CALL "SUBP"
           DISPLAY "AFTER-CALL"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EC-USER-OVR PIC X(3) VALUE "SUB".
       PROCEDURE DIVISION RAISING EC-USER-OVR.
           DISPLAY EC-USER-OVR
           GOBACK RAISING EXCEPTION EC-USER-OVR.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
