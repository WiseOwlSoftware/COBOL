      *>--- conformance-case
      *> id: 2014-GR-14_9_30_3-1
      *> rules: [2014-GR-14.9.30.3-1]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.30.3 GR1 (RELEASE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-FLOW-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S301F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "s1.tmp".
           SELECT SG ASSIGN TO "s2.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR PIC X(3).
       SD SG.
       01 GR PIC X(3).
       WORKING-STORAGE SECTION.
       01 EOS PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-RELEASE.
       H-P.
           DISPLAY "H=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       MAIN.
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IS INP
               OUTPUT PROCEDURE IS OUTP
           DISPLAY "DONE"
           STOP RUN.
       INP SECTION.
       INP-1.
           MOVE "ZZZ" TO GR
           RELEASE GR
           MOVE "AAA" TO SR
           RELEASE SR.
       OUTP SECTION.
       OUTP-1.
           PERFORM UNTIL EOS = "Y"
               RETURN SF AT END MOVE "Y" TO EOS
                   NOT AT END DISPLAY SR
               END-RETURN
           END-PERFORM.
