      *>--- conformance-case
      *> id: pb7752_low_order_digits_past_38_positions
      *> rules: [GR-14.6.8.2-4, GR-14.9.25.4-6, 2002-GR-8.3.1.2.2.1-4,
      *>    2014-GR-8.3.1.2.2.1-4, GR-8.3.3.3.2-4, 2014-SR-14.7.6-2,
      *>    SR-14.7.7-2, 2014-GR-14.6.8.1-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7752 - the receiving digits of PIC 9P(20) begin 21
      *> positions left of the decimal point, and a sender may have
      *> 31 digits right of it, so more than 38 digit positions
      *> are truncated: "transferred to the receiving digits with
      *> zero fill or truncation on either end as required" (14.6.8.2
      *> GR4). No digit of the sender reaches the receiver, whose
      *> value is zero, in a MOVE, in COMPUTE and with ROUNDED (the
      *> value is far below half a unit of the receiver's last
      *> digit). The control sends a digit the receiver keeps.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7752P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC SV9(31) VALUE -.0000000000000000000000000000015.
       01 P PIC S9P(20) VALUE 300000000000000000000.
       01 E PIC -(22)9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE .0000000000000000000000000000015 TO P
           MOVE P TO E
           DISPLAY "LITERAL " E
           MOVE 300000000000000000000 TO P
           MOVE S TO P
           MOVE P TO E
           DISPLAY "ITEM    " E
           MOVE 300000000000000000000 TO P
           COMPUTE P = S
           MOVE P TO E
           DISPLAY "COMPUTE " E
           MOVE 300000000000000000000 TO P
           COMPUTE P ROUNDED = S
             ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-COMPUTE
           MOVE P TO E
           DISPLAY "ROUNDED " E
           MOVE 1500000000000000000000 TO P
           MOVE P TO E
           DISPLAY "CONTROL " E
           STOP RUN.
