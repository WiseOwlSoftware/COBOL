      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_3-p3
      *> rules: [2002-GR-8.5.1.5.3-p3, 2014-GR-8.5.1.5.3-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.5.3 p3: "Alignment of elementary bit data items of
      *> level 1 or level 77 and a level 1 bit group are at the first
      *> bit of a byte." An elementary level 1 bit item E, a level 77
      *> one F and a level 1 bit group G, each based, take the address
      *> of the one character item X, which is the address of a byte
      *> (§2002:8.5.1.5.1). All three begin at the first bit of that
      *> byte, so the boolean value moved to E is the value F and G1
      *> hold, and the one moved to G is the value of E and F. An item
      *> aligned at another bit of the byte holds another value.
      *> §2014:8.5.1.5.3 p3 is the same sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITALIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE SPACE.
       01 E PIC 1(4) USAGE BIT BASED.
       77 F PIC 1(4) USAGE BIT BASED.
       01 G GROUP-USAGE BIT BASED.
          05 G1 PIC 1(3).
          05 G2 PIC 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET ADDRESS OF E TO ADDRESS OF X
           SET ADDRESS OF F TO ADDRESS OF X
           SET ADDRESS OF G TO ADDRESS OF X
           MOVE B"0110" TO E
           IF F = B"0110"
               DISPLAY "LEVEL 77 AT THE FIRST BIT"
           ELSE
               DISPLAY "LEVEL 77 MISPLACED"
           END-IF
           IF G1 = B"011" AND G2 = B"0"
               DISPLAY "GROUP AT THE FIRST BIT"
           ELSE
               DISPLAY "GROUP MISPLACED"
           END-IF
           MOVE B"1001" TO G
           IF E = B"1001" AND F = B"1001"
               DISPLAY "ITEMS HOLD THE GROUP"
           ELSE
               DISPLAY "ITEMS MISPLACED"
           END-IF
           STOP RUN.
