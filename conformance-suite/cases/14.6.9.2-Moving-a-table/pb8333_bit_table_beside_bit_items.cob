      *>--- conformance-case
      *> id: pb8333_bit_table_beside_bit_items
      *> rules: [GR-14.6.9.2-1, GR-14.6.9.2-2, GR-14.6.9.3-p2,
      *>    GR-8.5.1.12.2-p2, GR-8.5.1.6.3-p1, 2014-GR-14.6.9-2,
      *>    2014-GR-8.5.1.9-1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the device form of a boolean item in DISPLAY is
      *> the implementor's (§2023:14.9.11.4 GR1).
      *>
      *> kb/Work PB8333: a fixed table of bit items beside other bit
      *> items, opposite a dynamic-capacity table.
      *>
      *> ISO 8.5.1.12.2: "Two tables correspond if at least one of them
      *> is a dynamic-capacity table and they occupy the same relative
      *> byte positions within their groups." 8.5.1.6.3 puts a bit item
      *> that follows one of its level at the next bit, so in each
      *> group below T starts at byte 1, each occurrence is a byte, and
      *> the item after T starts at a byte:
      *>   R  T is followed by 4 bits;
      *>   S  T and the 4 bits are the items of a bit group;
      *>   U  T follows two items of 4 bits, which are byte 0;
      *>   W  T has 4 bits an occurrence, each aligned to a byte;
      *>   Z  T has one occurrence.
      *>
      *> 14.6.9.2: V has two occurrences, so the third one of R, S, U
      *> and W is space filled, and a space is the byte 00100000 (1 to
      *> 4, each equal to its sender by 14.6.9.3). 5 to 8 are the
      *> reverse: three occurrences arrive. In 9 the "superfluous
      *> elements are not moved". 10 and 11 pass R by reference to a
      *> formal of V's description.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8333.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V.
          05 A PIC X VALUE "h".
          05 T PIC 1(8) USAGE BIT OCCURS DYNAMIC
             CAPACITY IN VC FROM 1 TO 6.
          05 B PIC 1(4) USAGE BIT VALUE B"0101".
          05 E PIC X VALUE "d".
       01 R.
          05 A PIC X.
          05 T PIC 1(8) USAGE BIT OCCURS 3.
          05 B PIC 1(4) USAGE BIT.
          05 E PIC X.
       01 S.
          05 A PIC X.
          05 SG GROUP-USAGE BIT.
             10 T PIC 1(8) OCCURS 3.
             10 B PIC 1(4).
          05 E PIC X.
       01 U.
          05 A1 PIC 1(4) USAGE BIT.
          05 A2 PIC 1(4) USAGE BIT.
          05 T PIC 1(8) USAGE BIT OCCURS 3.
          05 B PIC 1(4) USAGE BIT.
          05 E PIC X.
       01 Y.
          05 A PIC X VALUE "h".
          05 T PIC 1(4) USAGE BIT ALIGNED OCCURS DYNAMIC
             CAPACITY IN YC FROM 1 TO 6.
          05 B PIC 1(4) USAGE BIT VALUE B"1001".
          05 E PIC X VALUE "d".
       01 W.
          05 A PIC X.
          05 T PIC 1(4) USAGE BIT ALIGNED OCCURS 3.
          05 B PIC 1(4) USAGE BIT ALIGNED.
          05 E PIC X.
       01 Z.
          05 A PIC X.
          05 T PIC 1(8) USAGE BIT OCCURS 1.
          05 B PIC 1(4) USAGE BIT.
          05 E PIC X.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET VC TO 2. SET YC TO 2.
           MOVE B"01000001" TO T OF V (1).
           MOVE B"01000010" TO T OF V (2).
           MOVE B"0011" TO T OF Y (1).
           MOVE B"1100" TO T OF Y (2).
           MOVE V TO R.
           DISPLAY "1 " A OF R " " T OF R (1) " " T OF R (2) " "
               T OF R (3) " " B OF R " " E OF R.
           IF V = R DISPLAY "1 EQUAL" ELSE DISPLAY "1 ?".
           MOVE V TO S.
           DISPLAY "2 " A OF S " " T OF S (1) " " T OF S (2) " "
               T OF S (3) " " B OF S " " E OF S.
           IF V = S DISPLAY "2 EQUAL" ELSE DISPLAY "2 ?".
           MOVE V TO U.
           DISPLAY "3 " A1 A2 " " T OF U (1) " " T OF U (2) " "
               T OF U (3) " " B OF U " " E OF U.
           IF V = U DISPLAY "3 EQUAL" ELSE DISPLAY "3 ?".
           MOVE Y TO W.
           DISPLAY "4 " A OF W " " T OF W (1) " " T OF W (2) " "
               T OF W (3) " " B OF W " " E OF W.
           IF Y = W DISPLAY "4 EQUAL" ELSE DISPLAY "4 ?".
           MOVE B"01100100" TO T OF R (3) T OF S (3) T OF U (3).
           MOVE B"0110" TO B OF R B OF S B OF U B OF W T OF W (3).
           MOVE "f" TO E OF R E OF S E OF U E OF W.
           IF V = R DISPLAY "5 ?" ELSE DISPLAY "5 UNEQUAL".
           MOVE R TO V. DISPLAY "5 " WITH NO ADVANCING.
           PERFORM SHOW-V.
           SET VC TO 1.
           MOVE S TO V. DISPLAY "6 " WITH NO ADVANCING.
           PERFORM SHOW-V.
           SET VC TO 1.
           MOVE U TO V. DISPLAY "7 " WITH NO ADVANCING.
           PERFORM SHOW-V.
           MOVE W TO Y. MOVE YC TO N.
           DISPLAY "8 " A OF Y " " T OF Y (1) " " T OF Y (2) " "
               T OF Y (3) " " B OF Y " " E OF Y " " N.
           MOVE V TO Z.
           DISPLAY "9 " A OF Z " " T OF Z (1) " " B OF Z " " E OF Z.
           CALL "PB8333S" AS NESTED USING R.
           DISPLAY "11 " A OF R " " T OF R (1) " " T OF R (2) " "
               T OF R (3) " " B OF R " " E OF R.
           STOP RUN.
       SHOW-V.
           MOVE VC TO N.
           DISPLAY A OF V " " T OF V (1) " " T OF V (2) " "
               T OF V (3) " " B OF V " " E OF V " " N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8333S.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 L.
          05 A PIC X.
          05 T PIC 1(8) USAGE BIT OCCURS DYNAMIC
             CAPACITY IN LC FROM 1 TO 6.
          05 B PIC 1(4) USAGE BIT.
          05 E PIC X.
       PROCEDURE DIVISION USING L.
       SUB-P.
           MOVE LC TO N.
           DISPLAY "10 " A " " T (1) " " T (2) " " T (3) " " B " " E
               " " N.
           MOVE B"01011010" TO T (2). MOVE B"1111" TO B.
           EXIT PROGRAM.
       END PROGRAM PB8333S.
       END PROGRAM PB8333.
