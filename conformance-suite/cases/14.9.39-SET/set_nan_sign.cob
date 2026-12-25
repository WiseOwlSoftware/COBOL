      *>--- conformance-case
      *> id: set_nan_sign
      *> rules: [GR-14.9.39.4-34, GR-14.9.39.4-35, 2014-GR-14.9.35.3-34,
      *>    2014-GR-14.9.35.3-35, FMT-14.9.39.2, GR-14.9.39.1-p1,
      *>    2014-FMT-14.9.35.1]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-18]
      *> source-format: fixed
      *>---
      *> Fails if a NaN has the wrong sign.
      *> §2023:14.9.39.4 GR34 and GR35 (§2014:14.9.35.3 GR34 and GR35),
      *> for a quiet and a signaling NaN: "If the SIGN phrase is
      *> specified, the sign of the content is set according to the SIGN
      *> specification, otherwise the sign is positive."
      *> §2023:8.8.4.7.4 GR2 (§2014:8.8.4.1.6.3 GR2): for a standard
      *> floating-point item IS POSITIVE and IS NEGATIVE give the sign
      *> of the content, a NaN's too. Before each SET without SIGN the
      *> content is negative, and SHOW asks for a NaN first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETNANSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-64.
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
           MOVE -1 TO F
           SET CONTENT OF F TO FLOAT-NOT-A-NUMBER-SIGNALING
           PERFORM SHOW
           SET CONTENT OF F TO FLOAT-NOT-A-NUMBER-SIGNALING
               SIGN NEGATIVE
           SET CONTENT OF F TO FLOAT-NOT-A-NUMBER-SIGNALING
               SIGN POSITIVE
           PERFORM SHOW
           STOP RUN.
       SHOW.
           IF F IS NOT FLOAT-NOT-A-NUMBER
               DISPLAY "NO NAN"
           END-IF
           IF F IS NEGATIVE
               DISPLAY "NEGATIVE"
           END-IF
           IF F IS POSITIVE
               DISPLAY "POSITIVE"
           END-IF.
