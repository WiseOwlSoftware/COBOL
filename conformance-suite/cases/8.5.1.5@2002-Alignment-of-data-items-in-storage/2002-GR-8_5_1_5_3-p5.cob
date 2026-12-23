      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_3-p5
      *> rules: [2002-GR-8.5.1.5.3-p5, 2014-GR-8.5.1.5.3-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.3 p5: "The alignment of the start of a group item
      *> and the alignment of the first item within that group, when the
      *> first item is a bit data item, are at the same bit position in
      *> storage." The based record R and the based level 1 bit item E
      *> take the address of the one character item X. E begins at the
      *> first bit of the byte (p3), the record at that byte, and so
      *> its groups G and H and their first item B1: the first three
      *> bits of E are the value of B1 and the next four that of B2,
      *> which follows it at the next bit position (p1). A first item
      *> set at another bit than its group holds another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE SPACE.
       01 E PIC 1(7) USAGE BIT BASED.
       01 R BASED.
          05 G.
             10 H.
                15 B1 PIC 1(3) USAGE BIT.
                15 B2 PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET ADDRESS OF E TO ADDRESS OF X
           SET ADDRESS OF R TO ADDRESS OF X
           MOVE B"1010010" TO E
           IF B1 = B"101" AND B2 = B"0010"
               DISPLAY "ALIGNED"
           ELSE
               DISPLAY "MISALIGNED"
           END-IF
           STOP RUN.
