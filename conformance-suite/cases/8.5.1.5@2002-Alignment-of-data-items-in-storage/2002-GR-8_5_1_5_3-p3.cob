      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_3-p3
      *> rules: [2002-GR-8.5.1.5.3-p3, 2014-GR-8.5.1.5.3-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.5.3 p3 and §2014:8.5.1.5.3 p3: "Alignment of
      *> elementary bit data items of level 1 or level 77 and a level 1
      *> bit group are at the first bit of a byte."
      *> The address of X is that of its first byte (§2002:8.5.1.5.1).
      *> All the based items take it. W takes the value of eight zeros
      *> and then that of eight ones, and the second character of X is
      *> a space after both. If a bit of W were in the second byte, one
      *> of the two values would change it, whatever bits a space has.
      *> So the eight bits of W are the first byte. The last value of W
      *> has another four bits at each other place of the byte, so E, F
      *> and G hold 0110 only if they begin at the first bit too.
      *> Fails if W runs into the second byte, or if an item begins at
      *> another bit of the byte, all four alike or one alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITFIRST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(2) VALUE SPACES.
       01 REACHED PIC X VALUE "N".
       01 W PIC 1(8) USAGE BIT BASED.
       01 E PIC 1(4) USAGE BIT BASED.
       77 F PIC 1(4) USAGE BIT BASED.
       01 G GROUP-USAGE BIT BASED.
          05 G1 PIC 1(3).
          05 G2 PIC 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET ADDRESS OF W TO ADDRESS OF X
           SET ADDRESS OF E TO ADDRESS OF X
           SET ADDRESS OF F TO ADDRESS OF X
           SET ADDRESS OF G TO ADDRESS OF X
           MOVE B"00000000" TO W
           IF X (2:1) NOT = SPACE MOVE "Y" TO REACHED END-IF
           MOVE SPACES TO X
           MOVE B"11111111" TO W
           IF X (2:1) NOT = SPACE MOVE "Y" TO REACHED END-IF
           MOVE B"01101001" TO W
           IF REACHED = "N" DISPLAY "W IN ONE BYTE"
           ELSE DISPLAY "W IN TWO BYTES" END-IF
           IF E = B"0110" DISPLAY "LEVEL 1 FIRST" ELSE
               DISPLAY "LEVEL 1 WRONG" END-IF
           IF F = B"0110" DISPLAY "LEVEL 77 FIRST" ELSE
               DISPLAY "LEVEL 77 WRONG" END-IF
           IF G1 = B"011" AND G2 = B"0" DISPLAY "GROUP FIRST" ELSE
               DISPLAY "GROUP WRONG" END-IF
           STOP RUN.
