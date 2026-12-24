      *>--- conformance-case
      *> id: 2002-RV-15_12_3-3
      *> rules: [2002-RV-15.12.3-3]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-4]
      *> source-format: fixed
      *>---
      *> §2002:15.12.3 RV3 (BYTE-LENGTH function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYTLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X.
          05 B USAGE BINARY-LONG SYNCHRONIZED.
          05 C PIC X.
       01 P USAGE POINTER.
       01 K PIC 9(4).
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF G
           PERFORM VARYING K FROM 0 BY 1
                   UNTIL P = ADDRESS OF C OR K > 100
              SET P UP BY 1
           END-PERFORM
           IF FUNCTION BYTE-LENGTH(G) >= K + FUNCTION BYTE-LENGTH(C)
              DISPLAY "OK"
           ELSE
              DISPLAY "FILLER NOT COUNTED"
           END-IF
           STOP RUN.
