      *>--- conformance-case
      *> id: pb5351_all_literal_integer_sender_2002
      *> rules: [2002-GR-14.8.24.3-4]
      *> accept: [2002]
      *> requires: [2002-B.3-3, 2002-B.3-6]
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.3 GR4b, rule 3 b: a figurative constant sent to a
      *> numeric or numeric-edited item is an unsigned INTEGER of the
      *> receiver's digit count, both sides of the decimal point
      *> counted, so the move aligns it by decimal point.
      *> 1) ALL "9" to PIC 99V99 is the integer 9999, stored 99.00:
      *>    §2002:G.1 item 2, "if the item is PIC 99V99 you get 99.00
      *>    and not 99.99". Usages DISPLAY, PACKED-DECIMAL and BINARY.
      *> 2) ALL "5" to PIC ZZ9.99 is the integer 55555, edited 555.00.
      *> 3) ALL "7" to PIC 9(4) is the integer 7777.
      *> 4) ALL "5" to PIC +9.999E+99, four digits in its significand,
      *>    is the integer 5555, edited +5.555E+03.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5351A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ND   PIC 99V99.
       01 NP   PIC 99V99 PACKED-DECIMAL.
       01 NB   PIC 99V99 BINARY.
       01 NE   PIC ZZ9.99.
       01 NI   PIC 9(4).
       01 NIX  PIC ZZZ9.
       01 NF   PIC +9.999E+99.
       01 SHOWN PIC 99.99.
       PROCEDURE DIVISION.
           MOVE ALL "9" TO ND NP NB
           MOVE ND TO SHOWN
           DISPLAY "DISPLAY " SHOWN
           MOVE NP TO SHOWN
           DISPLAY "PACKED " SHOWN
           MOVE NB TO SHOWN
           DISPLAY "BINARY " SHOWN
           MOVE ALL "5" TO NE
           DISPLAY "EDITED " NE
           MOVE ALL "7" TO NI
           MOVE NI TO NIX
           DISPLAY "INTEGER " NIX
           MOVE ALL "5" TO NF
           DISPLAY "FLOATING " NF
           STOP RUN.
