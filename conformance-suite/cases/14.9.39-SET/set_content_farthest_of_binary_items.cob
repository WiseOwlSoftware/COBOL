      *>--- conformance-case
      *> id: set_content_farthest_of_binary_items
      *> rules: [GR-14.9.39.4-32, 2014-GR-14.9.35.3-32]
      *> accept: {from: 2014}
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR32 a) (§2023:14.9.39.4 GR32): "the content is
      *> set to the value farthest away from zero permitted by the
      *> specifications of identifier-14"; c) the sign is that of the
      *> SIGN phrase, "otherwise, the sign of identifier-14 shall be set
      *> to indicate that the content is positive."
      *> S and U have no PICTURE clause: their usage gives the values
      *> that are permitted. A BINARY-SHORT SIGNED item has at least
      *> those between -32768 and 32768, a BINARY-CHAR UNSIGNED item at
      *> least those from 0 to 255 (§2014:13.18.60.3 GR11); the
      *> implementor may allow more. The class condition
      *> FARTHEST-FROM-ZERO is true of "the numeric value farthest from
      *> zero that may be contained in that data item"
      *> (§2014:8.8.4.1.3.3 GR3).
      *> Each line shows whether the content is at least the value that
      *> every compiler permits, and whether it is the farthest one. The
      *> SIGN phrase is written for S, whose two limits may differ
      *> (§2014:14.9.35.2 SR31 b).
      *> Fails if all nines, 9999 or 99, are stored, or if the sign is
      *> wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031SFB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE BINARY-SHORT SIGNED.
       01 U USAGE BINARY-CHAR UNSIGNED.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO S U
           SET CONTENT OF S TO FARTHEST-FROM-ZERO SIGN POSITIVE
           IF S >= 32767 DISPLAY "S AT LEAST 32767"
               ELSE DISPLAY "S TOO SMALL" END-IF
           PERFORM CLASS-OF-S
           SET CONTENT OF S TO FARTHEST-FROM-ZERO SIGN NEGATIVE
           IF S <= -32767 DISPLAY "S AT MOST -32767"
               ELSE DISPLAY "S TOO LARGE" END-IF
           PERFORM CLASS-OF-S
           SET CONTENT OF U TO FARTHEST-FROM-ZERO
           IF U >= 255 DISPLAY "U AT LEAST 255"
               ELSE DISPLAY "U TOO SMALL" END-IF
           IF U IS FARTHEST-FROM-ZERO DISPLAY "FARTHEST"
               ELSE DISPLAY "NOT THE FARTHEST" END-IF
           STOP RUN.
       CLASS-OF-S.
           IF S IS FARTHEST-FROM-ZERO DISPLAY "FARTHEST"
               ELSE DISPLAY "NOT THE FARTHEST" END-IF.
