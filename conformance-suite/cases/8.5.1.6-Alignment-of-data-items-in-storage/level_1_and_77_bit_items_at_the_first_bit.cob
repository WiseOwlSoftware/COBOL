      *>--- conformance-case
      *> id: level_1_and_77_bit_items_at_the_first_bit
      *> rules: [GR-8.5.1.6.3-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.3: "Alignment of elementary bit data items of
      *> level 1 or level 77 and a level 1 bit group are at the first
      *> bit of a byte." A level 1 bit item E, a level 77 one F and a
      *> level 1 bit group G, each based, take the address of the
      *> character item X, which is that of a byte (§2023:8.5.1.6.1).
      *> So all three begin at the same bit: a value moved to one of
      *> them is the value that the other two hold. W, of eight bits,
      *> takes the address too, the value of eight zeros and then that
      *> of eight ones, and the second character of X is a space after
      *> both. If a bit of W were in the second byte, one of the two
      *> values would change it, whatever bits a space has. So the
      *> eight bits of W are the first byte, and its first four bits
      *> are what E, F and G hold: 0110 of 01101001, which no other
      *> four bits of that value are.
      *> Fails if W runs into the second byte, or if an item begins at
      *> another bit of the byte, all four alike or one alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BBIT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(2) VALUE SPACES.
       01  REACHED PIC X VALUE "N".
       01  W PIC 1(8) USAGE BIT BASED.
       01  E PIC 1(4) USAGE BIT BASED.
       77  F PIC 1(4) USAGE BIT BASED.
       01  G GROUP-USAGE BIT BASED.
           05  G1 PIC 1(3).
           05  G2 PIC 1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET ADDRESS OF W TO ADDRESS OF X
           SET ADDRESS OF E TO ADDRESS OF X
           SET ADDRESS OF F TO ADDRESS OF X
           SET ADDRESS OF G TO ADDRESS OF X
           MOVE B"0110" TO E
           IF F = B"0110" DISPLAY "77 AS 01"
           ELSE DISPLAY "77 ELSEWHERE" END-IF
           IF G1 = B"011" AND G2 = B"0" DISPLAY "GROUP AS 01"
           ELSE DISPLAY "GROUP ELSEWHERE" END-IF
           MOVE B"1001" TO G
           IF E = B"1001" DISPLAY "01 AS GROUP"
           ELSE DISPLAY "01 ELSEWHERE" END-IF
           MOVE B"0101" TO F
           IF E = B"0101" AND G = B"0101" DISPLAY "BOTH AS 77"
           ELSE DISPLAY "BOTH ELSEWHERE" END-IF
           MOVE SPACES TO X
           MOVE B"00000000" TO W
           IF X (2:1) NOT = SPACE MOVE "Y" TO REACHED END-IF
           MOVE SPACES TO X
           MOVE B"11111111" TO W
           IF X (2:1) NOT = SPACE MOVE "Y" TO REACHED END-IF
           IF REACHED = "N" DISPLAY "W IN ONE BYTE"
           ELSE DISPLAY "W IN TWO BYTES" END-IF
           MOVE B"01101001" TO W
           IF E = B"0110" DISPLAY "01 AT THE FIRST BIT"
           ELSE DISPLAY "01 AT ANOTHER BIT" END-IF
           IF F = B"0110" DISPLAY "77 AT THE FIRST BIT"
           ELSE DISPLAY "77 AT ANOTHER BIT" END-IF
           IF G = B"0110" DISPLAY "GROUP AT THE FIRST BIT"
           ELSE DISPLAY "GROUP AT ANOTHER BIT" END-IF
           STOP RUN.
