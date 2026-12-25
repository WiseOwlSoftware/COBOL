      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-10-2
      *> rules: [2014-GR-14.9.36.3-10, GR-14.9.40.4-10,
      *>    2002-GR-14.8.36.3-9]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.3 GR10 (SORT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DCL.
       ENVIRONMENT DIVISION.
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
           RETURN SW AT END CONTINUE END-RETURN.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-SORT-MERGE-ACTIVE.
       D1-P.
           DISPLAY "CAUGHT"
           STOP RUN.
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
           OPEN INPUT NF.
       OUT-P SECTION.
       OUT-1.
           RETURN SW AT END DISPLAY "EOF" NOT AT END DISPLAY "O=" SR
           END-RETURN.
       
