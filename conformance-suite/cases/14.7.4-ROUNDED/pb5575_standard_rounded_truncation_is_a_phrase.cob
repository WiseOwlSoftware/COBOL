      *>--- conformance-case
      *> id: pb5575_standard_rounded_truncation_is_a_phrase
      *> rules: [GR-14.7.4.3-2, 2014-GR-8.8.1.3.1.3.1-3,
      *>    2014-GR-8.8.1.3.1.3.4-3, 2014-GR-8.8.1.3.1.3.4-p1,
      *>    2014-DOC-A.3-4, 2014-DOC-A.4.2-1, 2014-GR-8.8.1.3.1.3.1-p2]
      *> accept: [2014]
      *> requires: [A.3-9, A.3-14, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB5575 - under ARITHMETIC IS STANDARD (2014) the 31-digit
      *> rounding of a final transfer belongs only to a resultant "for which
      *> the ROUNDED phrase has not been specified" (§2014:8.8.1.3.1.3.4
      *> situation 3, and §2014:8.8.1.3.1.3.1 the same). ROUNDED MODE IS
      *> TRUNCATION is a ROUNDED phrase whose mode is truncation, and so is
      *> a bare ROUNDED under DEFAULT ROUNDED MODE IS TRUNCATION. The
      *> compiler read the mode alone and rounded both to 31 digits first.
      *> Hand derivation, K = 3: 1 / K * K is the 32-digit
      *> .99999999999999999999999999999999 (§2014:8.8.1.3.4, each product
      *> truncated to 32 digits).
      *>   T1 COMPUTE R ROUNDED MODE IS TRUNCATION: the phrase is written,
      *>      so no 31-digit rounding; truncated to PIC V9(5): .99999, and
      *>      no size error.
      *>   T2 the same without ROUNDED: rounded to 31 digits it is 1.000...,
      *>      which PIC V9(5) cannot hold: the size error condition.
      *>   T3 ADD CORRESPONDING G1 TO G2 ROUNDED MODE IS TRUNCATION, G1's F
      *>      .9999999999999999999999999999999 (31 digits) and G2's F
      *>      .000000000000000000000000000001 (PIC 9V9(30)): the sum
      *>      1.0000000000000000000000000000009 has 32 digits; truncated at
      *>      G2's 30 decimals it is 1.
      *>   T3N the same ADD without ROUNDED: the sum is rounded to 31 digits
      *>      first, 1.000000000000000000000000000001, which G2 holds.
      *>   T4 bare ROUNDED under DEFAULT ROUNDED MODE IS TRUNCATION: .99999.
      *> A leg fails if the written phrase is read by its mode: T1 and T4
      *> would then store .00000 with a size error, and T3 the T3N value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5575RT.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 3.
       01 R PIC V9(5).
       01 G1.
          05 F PIC V9(31) VALUE .9999999999999999999999999999999.
       01 G2.
          05 F PIC 9V9(30) VALUE .000000000000000000000000000001.
       01 G3.
          05 F PIC 9V9(30) VALUE .000000000000000000000000000001.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R ROUNDED MODE IS TRUNCATION = 1 / K * K
               ON SIZE ERROR DISPLAY "T1 BAD SIZE"
               NOT ON SIZE ERROR
                   IF R = .99999 DISPLAY "T1 OK" ELSE DISPLAY "T1 BAD"
                   END-IF
           END-COMPUTE
           COMPUTE R = 1 / K * K
               ON SIZE ERROR DISPLAY "T2 OK"
               NOT ON SIZE ERROR DISPLAY "T2 BAD"
           END-COMPUTE
           ADD CORRESPONDING G1 TO G2 ROUNDED MODE IS TRUNCATION
           IF F OF G2 = 1 DISPLAY "T3 OK" ELSE DISPLAY "T3 BAD" END-IF
           ADD CORRESPONDING G1 TO G3
           IF F OF G3 = 1.000000000000000000000000000001
               DISPLAY "T3N OK" ELSE DISPLAY "T3N BAD" END-IF
           CALL "PB5575RD"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5575RD.
       OPTIONS.
           ARITHMETIC IS STANDARD
           DEFAULT ROUNDED MODE IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 3.
       01 R PIC V9(5).
       PROCEDURE DIVISION.
       MAIN-D.
           COMPUTE R ROUNDED = 1 / K * K
               ON SIZE ERROR DISPLAY "T4 BAD SIZE"
               NOT ON SIZE ERROR
                   IF R = .99999 DISPLAY "T4 OK" ELSE DISPLAY "T4 BAD"
                   END-IF
           END-COMPUTE
           GOBACK.
       END PROGRAM PB5575RD.
       END PROGRAM PB5575RT.
