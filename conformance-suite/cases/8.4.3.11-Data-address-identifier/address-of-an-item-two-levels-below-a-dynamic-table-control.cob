      *>--- conformance-case
      *> id: address-of-an-item-two-levels-below-a-dynamic-table-control
      *> rules: [2014-SR-8.4.2.11.2-7, SR-8.4.3.11.3-6]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of
      *> address-of-an-item-two-levels-below-a-dynamic-table: the item
      *> has the same place in a table of fixed size.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7ATC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GT.
          05 TG OCCURS DYNAMIC CAPACITY IN TGC.
             10 TG-G.
                15 TG-B PIC X(4).
       01 FT.
          05 TF OCCURS 2 TIMES.
             10 TF-G.
                15 TF-B PIC X(4).
       01 B PIC X(4) BASED.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO TG-B(1)
           MOVE "EFGH" TO TF-B(1)
           SET P TO ADDRESS OF TF-B(1)
           SET ADDRESS OF B TO P
           DISPLAY B
           STOP RUN.
