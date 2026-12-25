      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-12
      *> rules: [2002-GR-14.8.36.3-12, 2014-GR-14.9.36.3-13,
      *>    GR-14.9.40.4-13]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.8.36.3 GR12 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G12REL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "g12relw.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-ACTIVE.
       D1-P.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "AFTER-SORT".
           STOP RUN.
       IN-P SECTION.
       IN-1.
           MOVE "B" TO SR.
           RELEASE SR.
       OUT-P SECTION.
       OUT-1.
           RETURN SW AT END DISPLAY "EOF"
               NOT AT END DISPLAY "O=" SR
           END-RETURN.
           PERFORM DO-REL.
       DO-REL SECTION.
       DR-1.
           DISPLAY "BEFORE-REL".
           MOVE "Z" TO SR.
           RELEASE SR.
           DISPLAY "AFTER-REL".
