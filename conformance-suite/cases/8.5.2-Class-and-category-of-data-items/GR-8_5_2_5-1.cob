      *>--- conformance-case
      *> id: GR-8_5_2_5-1
      *> rules: [GR-8.5.2.5-1, GR-8.5.2.1-p4, 2014-GR-8.5.2.4-1,
      *>    GR-8.5.2.5-p2, GR-8.5.2.1-p1, GR-8.5.2.1-T2.3,
      *>    2014-GR-8.5.2-T3.3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.5 item 1 and §2014:8.5.2.4 item 1: an item that
      *> its PICTURE describes as boolean is of category boolean. It
      *> takes a boolean literal, is compared with one, and a shorter
      *> value is filled with boolean zeros on the right
      *> (§2023:14.6.8): 11 gives 110.
      *> Fails if PIC 1(3) describes an item of another category: the
      *> boolean literals are then refused, or the value is not filled
      *> with zeros on the right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-BOOL PIC 1(3) VALUE B"101".
       01  RX      PIC X(3).
       PROCEDURE DIVISION.
           MOVE WS-BOOL TO RX
           DISPLAY RX
           IF WS-BOOL = B"101"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE B"11" TO WS-BOOL
           MOVE WS-BOOL TO RX
           DISPLAY RX
           STOP RUN.
