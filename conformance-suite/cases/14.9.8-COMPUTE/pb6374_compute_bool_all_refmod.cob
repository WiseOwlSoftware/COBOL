      *>--- conformance-case
      *> id: pb6374_compute_bool_all_refmod
      *> rules: [GR-14.9.8.4-3, GR-8.3.3.6.4-3,
      *>    2014-GR-14.9.7.3-3, 2002-GR-14.8.7.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6374 - the boolean value B-NOT ZERO stored by a boolean
      *> COMPUTE into a whole item and into reference-modified slices.
      *> ZERO under the unary B-NOT is not moved to, compared with, or
      *> paired in a binary operation with any sized item, so
      *> §2002:8.3.1.2.5.3 GR2c gives it one position: "When a figurative
      *> constant is other than ALL literal-1, the length of the string is
      *> one character." §2002:14.8.7.3 GR3: "The number of boolean
      *> positions in the value resulting from the evaluation of
      *> boolean-expression-1 is the number of boolean positions in the
      *> largest boolean item referenced in the expression", one here, and
      *> that value B"1" is moved to the receiver by the MOVE rules, where
      *> "any necessary alignment and zero filling takes place"
      *> (§2002:14.8.24.3 GR4d). §2023:8.3.3.6.4 GR3 b, §2023:14.9.8.4
      *> GR3 and §2023:14.6.8.6 give the same. A reference-modified receiver is its own
      *> data item, so the fill stays inside the slice.
      *> W  - COMPUTE B = B-NOT ZERO            -> 10000000 (the control)
      *> S1 - COMPUTE B(1:8) = B-NOT ZERO       -> 10000000
      *> S2 - COMPUTE B(3:4) = B-NOT ZERO       -> 00100000
      *> S3 - COMPUTE B(2:N) = B-NOT ZERO, N = 3, a run-time length
      *>                                        -> 01000000
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6374BAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(8) USAGE BIT VALUE B"00000000".
       01 N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE B = B-NOT ZERO
           IF B = B"10000000"
               DISPLAY "W OK"
           ELSE
               DISPLAY "W WRONG"
           END-IF
           MOVE B"00000000" TO B
           COMPUTE B(1:8) = B-NOT ZERO
           IF B = B"10000000"
               DISPLAY "S1 OK"
           ELSE
               DISPLAY "S1 WRONG"
           END-IF
           MOVE B"00000000" TO B
           COMPUTE B(3:4) = B-NOT ZERO
           IF B = B"00100000"
               DISPLAY "S2 OK"
           ELSE
               DISPLAY "S2 WRONG"
           END-IF
           MOVE B"00000000" TO B
           COMPUTE B(2:N) = B-NOT ZERO
           IF B = B"01000000"
               DISPLAY "S3 OK"
           ELSE
               DISPLAY "S3 WRONG"
           END-IF
           STOP RUN.
