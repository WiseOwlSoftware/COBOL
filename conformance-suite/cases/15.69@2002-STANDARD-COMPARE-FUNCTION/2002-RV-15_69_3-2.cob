      *>--- conformance-case
      *> id: 2002-RV-15_69_3-2
      *> rules: [2002-RV-15.69.3-2]
      *> accept: [2002]
      *> requires: [2002-B.3-8]
      *> source-format: fixed
      *>---
      *> §2002:15.69.3 RV2 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Format: STANDARD-COMPARE ( argument-1 argument-2 [
      *> ordering-name-1 ] [ argument-4 ] ); ordering-name-1 shall be
      *> associated with an ORDER TABLE; DEFAULT is reserved; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ORDER-NOT-SUPPORTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RES   PIC X(1) VALUE SPACE.
       01 WS-FLAG  PIC X(1) VALUE "N".
       01 WS-NAME  PIC X(22) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ORD-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ORDER-NOT-SUPPORTED.
       ORD-ERR-PARA.
           MOVE "Y" TO WS-FLAG
           MOVE FUNCTION EXCEPTION-STATUS TO WS-NAME
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           MOVE FUNCTION STANDARD-COMPARE("A" "B" 999)
             TO WS-RES
           DISPLAY "FLAG=" WS-FLAG
           DISPLAY "NAME=" WS-NAME
           STOP RUN.
