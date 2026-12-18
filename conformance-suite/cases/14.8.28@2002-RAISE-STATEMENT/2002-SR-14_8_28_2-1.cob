      *>--- conformance-case
      *> id: 2002-SR-14_8_28_2-1
      *> rules: [2002-SR-14.8.28.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.28.2 SR1 (RAISE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISEL3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-TRUNCATION.
       SZ-PARA.
           MOVE "Y" TO WS-FLAG
           IF FUNCTION EXCEPTION-STATUS = "EC-SIZE-TRUNCATION"
               DISPLAY "STATUS OK"
           ELSE
               DISPLAY "STATUS BAD"
           END-IF.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           RAISE EXCEPTION EC-SIZE-TRUNCATION
           IF WS-FLAG = "Y"
               DISPLAY "DECLARATIVE RAN"
           ELSE
               DISPLAY "DECLARATIVE NOT RUN"
           END-IF
           STOP RUN.
