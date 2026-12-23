      *>--- conformance-case
      *> id: RV-15_16_4-2
      *> rules: [RV-15.16.4-2, 2014-RV-15.15.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.16.4 RV2 (CHAR-NATIONAL function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:15.16.4 RV2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NATALPH.
       SPECIAL-NAMES.
           ALPHABET NATALPH FOR NATIONAL IS N"B" ALSO N"A", N"C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-POS PIC 9(9).
       01 G1.
          05 WS-C1 PIC N.
       01 G2.
          05 WS-C2 PIC N.
       01 GB.
          05 FILLER PIC N VALUE N"B".
       01 GA.
          05 FILLER PIC N VALUE N"A".
       PROCEDURE DIVISION.
           COMPUTE WS-POS = FUNCTION ORD(N"A")
           DISPLAY WS-POS
           MOVE FUNCTION CHAR-NATIONAL(WS-POS) TO WS-C1
           MOVE FUNCTION CHAR-NATIONAL(WS-POS) TO WS-C2
           IF G1 = GB
               DISPLAY "FIRST DEFINED"
           ELSE
               IF G1 = GA
                   DISPLAY "SECOND DEFINED"
               ELSE
                   DISPLAY "OTHER"
               END-IF
           END-IF
           IF G1 = G2
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           GOBACK.
