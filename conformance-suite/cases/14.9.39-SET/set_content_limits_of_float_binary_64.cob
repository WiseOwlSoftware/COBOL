      *>--- conformance-case
      *> id: set_content_limits_of_float_binary_64
      *> rules: [GR-14.9.39.4-32, GR-14.9.39.4-36, 2014-GR-14.9.35.3-32,
      *>    2014-GR-14.9.35.3-36]
      *> accept: {from: 2014}
      *> requires: [A.3-17]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR32 a): "the content is set to the value
      *> farthest away from zero permitted by the specifications of
      *> identifier-14"; GR36 a): "the content is set to the nonzero
      *> value nearest to zero permitted by the specifications of
      *> identifier-14". The note to §2014:13.18.60.3 GR14 gives both
      *> limits of a FLOAT-BINARY-64 item: 2**1024 - 2**971, about
      *> 1.7976931348623157E+308, and 2**-1074, about 4.9E-324.
      *> The next value below the first is about 1.79769313486231551E+308
      *> and the next one above the second about 9.9E-324, so each
      *> comparison is true of the limit alone. Infinity is greater than
      *> the first limit. Fails if infinity, the smallest normal value
      *> (about 2.2E-308) or the machine epsilon is stored.
      *> With SIGN NEGATIVE each limit has the other sign (GR32 c) and
      *> GR36 c).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCLFB64.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F USAGE FLOAT-BINARY-64.
       01  I USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       MAIN-P.
           SET CONTENT OF I TO FLOAT-INFINITY.
           SET CONTENT OF F TO FARTHEST-FROM-ZERO.
           IF F < I DISPLAY "FINITE" ELSE DISPLAY "INFINITE" END-IF.
           IF F > 1.7976931348623156E+308
               DISPLAY "FARTHEST"
           ELSE
               DISPLAY "NOT THE FARTHEST"
           END-IF.
           SET CONTENT OF F TO NEAREST-TO-ZERO.
           IF F > 0 DISPLAY "POSITIVE" ELSE DISPLAY "ZERO" END-IF.
           IF F < 9.0E-324
               DISPLAY "NEAREST"
           ELSE
               DISPLAY "NOT THE NEAREST"
           END-IF.
           SET CONTENT OF F TO FARTHEST-FROM-ZERO SIGN NEGATIVE.
           IF F < -1.7976931348623156E+308
               DISPLAY "NEGATIVE FARTHEST"
           ELSE
               DISPLAY "NOT THE NEGATIVE FARTHEST"
           END-IF.
           SET CONTENT OF F TO NEAREST-TO-ZERO SIGN NEGATIVE.
           IF F < 0 AND F > -9.0E-324
               DISPLAY "NEGATIVE NEAREST"
           ELSE
               DISPLAY "NOT THE NEGATIVE NEAREST"
           END-IF.
           STOP RUN.
