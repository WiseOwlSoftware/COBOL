      *>--- conformance-case
      *> id: GR-8_5_1_10_4-p3
      *> rules: [GR-8.5.1.10.4-p3, 2014-GR-8.5.1.7.3-p3]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.10.4. Truncation at the maximum length: MOVE, a function,
      *> a national item and a group MOVE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N23DLTRUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC X DYNAMIC LENGTH LIMIT 3.
       01 NA PIC N DYNAMIC LENGTH LIMIT 3.
       01 G1.
          05 F1 PIC X(2) VALUE "AB".
          05 D1 PIC X DYNAMIC LENGTH.
          05 Z1 PIC X VALUE "z".
       01 G2.
          05 F2 PIC X(2).
          05 D2 PIC X DYNAMIC LENGTH LIMIT 3.
          05 Z2 PIC X.
       PROCEDURE DIVISION.
           MOVE "abcde" TO A
           DISPLAY "MOVE [" A "]"
           MOVE FUNCTION UPPER-CASE("qwerty") TO A
           DISPLAY "FUNC [" A "]"
           MOVE N"123456" TO NA
           IF NA = N"123" AND FUNCTION BYTE-LENGTH(NA) = 6
               DISPLAY "NAT CUT"
           END-IF
           MOVE "abcde" TO D1
           MOVE G1 TO G2
           DISPLAY "GRP " F2 "[" D2 "]" Z2
           STOP RUN.
