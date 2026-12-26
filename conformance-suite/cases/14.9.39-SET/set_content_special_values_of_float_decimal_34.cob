      *>--- conformance-case
      *> id: set_content_special_values_of_float_decimal_34
      *> rules: [GR-14.9.39.4-33, GR-14.9.39.4-34, GR-14.9.39.4-35,
      *>    2014-GR-14.9.35.3-33, 2014-GR-14.9.35.3-34,
      *>    2014-GR-14.9.35.3-35, 2014-GR-8.8.4.1.3.3-3,
      *>    GR-8.8.4.4.4-3]
      *> accept: {from: 2014}
      *> requires: [A.3-19]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR33, GR34 and GR35 (§2023:14.9.39.4 GR33 to
      *> GR35): the content is set to a canonical representation of
      *> infinity, of a quiet NaN or of a signaling NaN "for the basic
      *> interchange format corresponding to the usage of
      *> identifier-14".
      *> The format of D is decimal128, a decimal one. The class
      *> condition tells the kinds apart (§2014:8.8.4.1.3.3 GR3): each
      *> line shows I for infinity, Q for a quiet NaN, S for a signaling
      *> NaN and F for a finite number, a dot where the condition is
      *> false. An infinity with SIGN NEGATIVE is below every finite
      *> value, one without SIGN above.
      *> Fails if a decimal item takes a large finite value for the
      *> infinity, or a quiet NaN for the signaling one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031SFD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE FLOAT-DECIMAL-34.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO D
           PERFORM SHOW-D
           SET CONTENT OF D TO FLOAT-INFINITY
           PERFORM SHOW-D
           IF D > 9.0E+300 DISPLAY "ABOVE"
               ELSE DISPLAY "NOT ABOVE" END-IF
           SET CONTENT OF D TO FLOAT-INFINITY SIGN NEGATIVE
           PERFORM SHOW-D
           IF D < -9.0E+300 DISPLAY "BELOW"
               ELSE DISPLAY "NOT BELOW" END-IF
           SET CONTENT OF D TO FLOAT-NOT-A-NUMBER
           PERFORM SHOW-D
           SET CONTENT OF D TO FLOAT-NOT-A-NUMBER-SIGNALING
           PERFORM SHOW-D
           STOP RUN.
       SHOW-D.
           MOVE "...." TO R
           IF D IS FLOAT-INFINITY MOVE "I" TO R (1:1) END-IF
           IF D IS FLOAT-NOT-A-NUMBER-QUIET
               MOVE "Q" TO R (2:1) END-IF
           IF D IS FLOAT-NOT-A-NUMBER-SIGNALING
               MOVE "S" TO R (3:1) END-IF
           IF D IS NUMERIC MOVE "F" TO R (4:1) END-IF
           DISPLAY R.
