      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-13-2
      *> rules: [2014-GR-14.9.36.3-13]
      *> accept: [2014]
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.3 GR13 (SORT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DCL.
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
           SELECT NF ASSIGN TO "NOFILE.DAT" FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X.
       FD NF.
       01 NR PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D0 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF.
       D0-P.
           DISPLAY "IN-DECL".
           MOVE "Z" TO SR. RELEASE SR.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-SORT-MERGE-ACTIVE.
       D1-P.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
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
           OPEN INPUT NF.
       
