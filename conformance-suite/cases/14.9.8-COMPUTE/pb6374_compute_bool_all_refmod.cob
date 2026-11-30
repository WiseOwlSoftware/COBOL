      *>--- conformance-case
      *> id: pb6374_compute_bool_all_refmod
      *> rules: [GR-14.9.8.4-3, GR-8.3.3.6.4-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB6374 - a positionless boolean value (B-NOT ZERO) stored
      *> by COMPUTE Format 2 fills EVERY position of its receiver, the
      *> whole item and a reference-modified slice alike. §2023:14.9.8.4:
      *> "The execution of a boolean-compute statement consists of the
      *> determination of a boolean value and the subsequent storing of
      *> that boolean value"; the figurative constant's string "is repeated
      *> character by character until the size of the resultant string is
      *> greater than or equal to the number of character positions in the
      *> associated data item" (§2023:8.3.3.6.4 GR2), and a
      *> reference-modified receiver is its own unique data item
      *> (8.4.3.3.4 GR5).
      *> W  - COMPUTE B = B-NOT ZERO            -> 11111111 (the control)
      *> S1 - COMPUTE B(1:8) = B-NOT ZERO       -> 11111111 (before the fix
      *>      the slice took ONE position, zero-padded: 10000000)
      *> S2 - COMPUTE B(3:4) = B-NOT ZERO       -> 00111100 (before: 00100000)
      *> S3 - COMPUTE B(2:N) = B-NOT ZERO, N = 3, a run-time length
      *>                                        -> 01110000
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6374BAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(8) USAGE BIT VALUE B"00000000".
       01 N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE B = B-NOT ZERO
           IF B = B"11111111"
               DISPLAY "W OK"
           ELSE
               DISPLAY "W WRONG"
           END-IF
           MOVE B"00000000" TO B
           COMPUTE B(1:8) = B-NOT ZERO
           IF B = B"11111111"
               DISPLAY "S1 OK"
           ELSE
               DISPLAY "S1 WRONG"
           END-IF
           MOVE B"00000000" TO B
           COMPUTE B(3:4) = B-NOT ZERO
           IF B = B"00111100"
               DISPLAY "S2 OK"
           ELSE
               DISPLAY "S2 WRONG"
           END-IF
           MOVE B"00000000" TO B
           COMPUTE B(2:N) = B-NOT ZERO
           IF B = B"01110000"
               DISPLAY "S3 OK"
           ELSE
               DISPLAY "S3 WRONG"
           END-IF
           STOP RUN.
