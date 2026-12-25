      *>--- conformance-case
      *> id: boolean_compute_of_b_not_zero
      *> rules: [GR-14.9.8.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> WiseOwl's own reading of the length of ZERO in B-NOT ZERO
      *> (kb/Work PB6374; VERSION_CHANGE_REFERENCE row 7.146). The value
      *> has no length of its own. From 2014 a boolean COMPUTE stores it
      *> (§2023:14.9.8.4 GR3), and it is repeated over the six positions
      *> of the receiving item: 111111. At 2002 "The resulting value is
      *> moved" (§2002:14.8.7.3 GR3), and the constant is one character
      *> long (§2002:8.3.1.2.5.3 GR2), so the other five positions are
      *> filled with zeros: 100000. Both receiving items, a bit group
      *> and an elementary item, hold something else before.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26BNZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H GROUP-USAGE BIT.
          05 HA PIC 1(6) VALUE B"010101".
       01 B6 PIC 1(6) USAGE BIT VALUE B"010101".
       01 E PIC X(6).
       PROCEDURE DIVISION.
       M-P.
           COMPUTE H = B-NOT ZERO
           MOVE H TO E
           DISPLAY "GROUP " E
           COMPUTE B6 = B-NOT ZERO
           MOVE B6 TO E
           DISPLAY "ITEM  " E
           GOBACK.
