      *>--- conformance-case
      *> id: 2014-SR-14_9_30_2-2
      *> rules: [2014-SR-14.9.30.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.30.2 SR2 (RELEASE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S302N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "s302.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR PIC N(5).
       WORKING-STORAGE SECTION.
       01 WN PIC N(5).
       01 EOS PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IS INP
               OUTPUT PROCEDURE IS OUTP
           STOP RUN.
       INP.
           RELEASE SR FROM FUNCTION UPPER-CASE(N"delta")
           RELEASE SR FROM FUNCTION UPPER-CASE(N"alpha").
       OUTP.
           PERFORM UNTIL EOS = "Y"
               RETURN SF AT END MOVE "Y" TO EOS
                   NOT AT END DISPLAY FUNCTION DISPLAY-OF(SR)
               END-RETURN
           END-PERFORM.
