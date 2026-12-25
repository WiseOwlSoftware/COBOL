      *>--- conformance-case
      *> id: pb7881_group_move_byte_order
      *> rules: [GR-14.9.25.4-4, 2014-GR-14.9.24.3-4,
      *>     GR-13.18.60.4-19, 2014-GR-13.18.60.3-18,
      *>    DOC-A.3-18, GR-14.9.25.4-6, 2014-GR-14.9.24.3-6]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-18]
      *> source-format: fixed
      *>---
      *> kb/Work PB7881 - ISO 2023:14.9.25.4 GR4 (2014:14.9.24.3 GR4): a
      *> group move is "treated exactly as if it were an alphanumeric to
      *> alphanumeric elementary move", with no conversion: the four bytes
      *> 3F800000 of V-L arrive in V-R, whose order is the other one, so V-R
      *> is not 1.0 and the two groups are equal. The elementary move of V-L
      *> to V-R converts the order (GR6 c)), so there V-R is 1.0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7881MV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-L.
           05  V-L USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
       01  G-R.
           05  V-R USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO V-L
           MOVE G-L TO G-R
           IF V-R NOT = 1 DISPLAY "V-R IS NOT 1" END-IF
           IF G-R = G-L DISPLAY "SAME BYTES" END-IF
           MOVE V-L TO V-R
           IF V-R = 1 DISPLAY "V-R IS 1" END-IF
           IF G-R NOT = G-L DISPLAY "OTHER BYTES" END-IF
           STOP RUN.
