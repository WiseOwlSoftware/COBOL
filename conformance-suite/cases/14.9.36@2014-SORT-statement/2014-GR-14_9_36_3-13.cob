      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-13
      *> rules: [2014-GR-14.9.36.3-13, 2014-GR-14.6.12.1.5-T14.118]
      *> accept: [2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.3 GR13 (SORT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT S2 ASSIGN TO "S2.TMP".
           SELECT M1F ASSIGN TO "M1.DAT".
           SELECT M2F ASSIGN TO "M2.DAT".
           SELECT MO ASSIGN TO "MO.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X.
       SD S2.
       01 SR2 PIC X.
       FD M1F.
       01 M1R PIC X.
       FD M2F.
       01 M2R PIC X.
       FD MO.
       01 MOR PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-SORT-MERGE-ACTIVE.
       D1-P.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT M1F. MOVE "1" TO M1R. WRITE M1R. CLOSE M1F.
           OPEN OUTPUT M2F. MOVE "2" TO M2R. WRITE M2R. CLOSE M2F.
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS IN-P OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "AFTER-SORT".
           STOP RUN.
       IN-P SECTION.
       IN-1.
           MOVE "B" TO SR. RELEASE SR.
       OUT-P SECTION.
       OUT-1.
           RETURN SW AT END DISPLAY "EOF" NOT AT END DISPLAY "O=" SR
           END-RETURN.
           DISPLAY "BEFORE".
           MERGE S2 ASCENDING KEY SR2 USING M1F M2F GIVING MO.
           DISPLAY "AFTER".
       
