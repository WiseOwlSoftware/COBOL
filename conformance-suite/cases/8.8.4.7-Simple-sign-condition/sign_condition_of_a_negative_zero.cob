      *>--- conformance-case
      *> id: sign_condition_of_a_negative_zero
      *> rules: [GR-8.8.4.7.4-2, 2014-GR-8.8.4.1.6.3-2]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.7.4 GR2 (§2014:8.8.4.1.6.3 GR2): the ZERO phrase
      *> is true for a zero "regardless of whether the sign of the
      *> content of data-name-1 is positive or negative", and the
      *> NEGATIVE phrase "if the sign of the content of the data item
      *> identified by data-name-1 is negative", regardless of a ZERO
      *> sign test.
      *> The first bit of a binary64 item is its sign; X holds the
      *> bytes of F, the high-order one first. 80 and seven bytes 00
      *> are the negative zero, eight bytes 00 the positive one. A test
      *> of the algebraic value finds neither zero negative or
      *> positive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8NZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(8).
       01  F REDEFINES X USAGE FLOAT-BINARY-64 HIGH-ORDER-LEFT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE X"8000000000000000" TO X
           DISPLAY "80"
           PERFORM TEST-P
           MOVE X"0000000000000000" TO X
           DISPLAY "00"
           PERFORM TEST-P
           STOP RUN.
       TEST-P.
           IF F IS ZERO DISPLAY "ZERO" END-IF
           IF F IS NEGATIVE DISPLAY "NEGATIVE" END-IF
           IF F IS POSITIVE DISPLAY "POSITIVE" END-IF.
