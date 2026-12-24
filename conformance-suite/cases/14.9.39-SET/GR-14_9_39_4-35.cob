      *>--- conformance-case
      *> id: GR-14_9_39_4-35
      *> rules: [GR-14.9.39.4-35, 2014-GR-14.9.35.3-35,
      *>    2014-FMT-14.9.35.1]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.4 GR35 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.39.4 GR35) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNANSET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-GRP.
          05 W-FLT USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
       01 W-BYTES REDEFINES W-GRP.
          05 W-B1 PIC X.
          05 W-REST PIC X(3).
       PROCEDURE DIVISION.
           MOVE ALL X"00" TO W-BYTES
           SET CONTENT OF W-FLT TO FLOAT-NOT-A-NUMBER-SIGNALING
           IF W-B1 = X"7F"
              DISPLAY "SNAN POSITIVE"
           ELSE
              IF W-B1 = X"FF"
                 DISPLAY "SNAN NEGATIVE"
              ELSE
                 DISPLAY "NOT A NAN"
              END-IF
           END-IF
           SET CONTENT OF W-FLT TO FLOAT-NOT-A-NUMBER-SIGNALING
               SIGN NEGATIVE
           IF W-B1 = X"FF"
              DISPLAY "SNAN NEGATIVE"
           ELSE
              DISPLAY "NOT NEGATIVE"
           END-IF
           STOP RUN.
