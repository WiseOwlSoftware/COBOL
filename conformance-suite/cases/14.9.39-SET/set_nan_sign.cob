      *>--- conformance-case
      *> id: set_nan_sign
      *> rules: [GR-14.9.39.4-34, GR-14.9.39.4-35, 2014-GR-14.9.35.3-34,
      *>    2014-GR-14.9.35.3-35]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-18]
      *> source-format: fixed
      *>---
      *> Fails if a NaN has the wrong sign.
      *> §2023:14.9.39.4 GR34 and GR35 (§2014:14.9.35.3 GR34 and GR35),
      *> for a quiet and a signaling NaN: "If the SIGN phrase is
      *> specified, the sign of the content is set according to the SIGN
      *> specification, otherwise the sign is positive."
      *> In the binary64 format of ISO/IEC 60559 the sign is the first
      *> bit and the eleven bits of the exponent follow it, all ones in
      *> a NaN. With HIGH-ORDER-LEFT the first byte is so X"7F" when
      *> positive and X"FF" when negative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETNANSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 F USAGE FLOAT-BINARY-64 HIGH-ORDER-LEFT.
       01 B REDEFINES G.
          05 B1 PIC X.
          05 FILLER PIC X(7).
       PROCEDURE DIVISION.
       M-P.
           SET CONTENT OF F TO FLOAT-NOT-A-NUMBER SIGN NEGATIVE
           PERFORM SHOW
           SET CONTENT OF F TO FLOAT-NOT-A-NUMBER
           PERFORM SHOW
           SET CONTENT OF F TO FLOAT-NOT-A-NUMBER-SIGNALING
               SIGN NEGATIVE
           PERFORM SHOW
           SET CONTENT OF F TO FLOAT-NOT-A-NUMBER SIGN POSITIVE
           PERFORM SHOW
           MOVE LOW-VALUES TO B
           SET CONTENT OF F TO FLOAT-NOT-A-NUMBER-SIGNALING
           PERFORM SHOW
           SET CONTENT OF F TO FLOAT-NOT-A-NUMBER-SIGNALING
               SIGN NEGATIVE
           SET CONTENT OF F TO FLOAT-NOT-A-NUMBER-SIGNALING
               SIGN POSITIVE
           PERFORM SHOW
           STOP RUN.
       SHOW.
           EVALUATE B1
               WHEN X"7F" DISPLAY "POSITIVE"
               WHEN X"FF" DISPLAY "NEGATIVE"
               WHEN OTHER DISPLAY "NO NAN"
           END-EVALUATE.
