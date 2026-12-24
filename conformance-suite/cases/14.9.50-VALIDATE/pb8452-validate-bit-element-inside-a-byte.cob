      *>--- conformance-case
      *> id: pb8452-validate-bit-element-inside-a-byte
      *> rules: [GR-14.9.50.4-7, GR-13.18.18.4-3, GR-8.5.1.6.3-p1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8452: VALIDATE of one occurrence of a bit group
      *> that does not start at the first bit of a byte.
      *>
      *> ISO 14.9.50.4 GR7a: "the value of the subscript or subscripts
      *> shall specify the particular occurrence of the data item to
      *> be processed". The input distribution stage moves each item
      *> of that occurrence to the item its DESTINATION clause names
      *> (13.18.18.4), so OE and OH take the bits of the occurrence
      *> the subscript names. Occurrence 2 starts at the eighth bit of
      *> the record and occurrence 3 at the fifteenth (8.5.1.6.3, "at
      *> the next bit position in storage"). A compiler that finds an
      *> item by the byte it is in moves other bits.
      *>
      *> The record is in turn a plain one, an external one, one whose
      *> address is taken, a based one and one with a REDEFINES. The
      *> first line is occurrence 2, the second is occurrence 3 by a
      *> data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8452V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O.
          05 OE PIC 1(3) USAGE BIT.
          05 OH PIC 1(2) USAGE BIT OCCURS 2.
       01 P1.
          05 G OCCURS 3 VARYING J GROUP-USAGE BIT.
             10 E PIC 1(3) DESTINATION OE.
             10 H PIC 1(2) OCCURS 2 VARYING I
                DESTINATION OH (I).
       01 E1 EXTERNAL.
          05 G OCCURS 3 VARYING J GROUP-USAGE BIT.
             10 E PIC 1(3) DESTINATION OE.
             10 H PIC 1(2) OCCURS 2 VARYING I
                DESTINATION OH (I).
       01 A1.
          05 G OCCURS 3 VARYING J GROUP-USAGE BIT.
             10 E PIC 1(3) DESTINATION OE.
             10 H PIC 1(2) OCCURS 2 VARYING I
                DESTINATION OH (I).
       01 B1 BASED.
          05 G OCCURS 3 VARYING J GROUP-USAGE BIT.
             10 E PIC 1(3) DESTINATION OE.
             10 H PIC 1(2) OCCURS 2 VARYING I
                DESTINATION OH (I).
       01 R1.
          05 G OCCURS 3 VARYING J GROUP-USAGE BIT.
             10 E PIC 1(3) DESTINATION OE.
             10 H PIC 1(2) OCCURS 2 VARYING I
                DESTINATION OH (I).
       01 R2 REDEFINES R1 PIC X(3).
       01 PT USAGE POINTER.
       01 V PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           ALLOCATE B1. SET PT TO ADDRESS OF A1.
           DISPLAY "PLAIN".
           MOVE B"0000000" TO G OF P1 (1).
           MOVE B"1011001" TO G OF P1 (2).
           MOVE B"0100110" TO G OF P1 (3).
           VALIDATE G OF P1 (2). DISPLAY OE " " OH (1) " " OH (2).
           MOVE 3 TO V.
           VALIDATE G OF P1 (V). DISPLAY OE " " OH (1) " " OH (2).
           DISPLAY "EXTERNAL".
           MOVE B"0000000" TO G OF E1 (1).
           MOVE B"1011001" TO G OF E1 (2).
           MOVE B"0100110" TO G OF E1 (3).
           VALIDATE G OF E1 (2). DISPLAY OE " " OH (1) " " OH (2).
           MOVE 3 TO V.
           VALIDATE G OF E1 (V). DISPLAY OE " " OH (1) " " OH (2).
           DISPLAY "ADDRESS OF".
           MOVE B"0000000" TO G OF A1 (1).
           MOVE B"1011001" TO G OF A1 (2).
           MOVE B"0100110" TO G OF A1 (3).
           VALIDATE G OF A1 (2). DISPLAY OE " " OH (1) " " OH (2).
           MOVE 3 TO V.
           VALIDATE G OF A1 (V). DISPLAY OE " " OH (1) " " OH (2).
           DISPLAY "BASED".
           MOVE B"0000000" TO G OF B1 (1).
           MOVE B"1011001" TO G OF B1 (2).
           MOVE B"0100110" TO G OF B1 (3).
           VALIDATE G OF B1 (2). DISPLAY OE " " OH (1) " " OH (2).
           MOVE 3 TO V.
           VALIDATE G OF B1 (V). DISPLAY OE " " OH (1) " " OH (2).
           DISPLAY "REDEFINES".
           MOVE B"0000000" TO G OF R1 (1).
           MOVE B"1011001" TO G OF R1 (2).
           MOVE B"0100110" TO G OF R1 (3).
           VALIDATE G OF R1 (2). DISPLAY OE " " OH (1) " " OH (2).
           MOVE 3 TO V.
           VALIDATE G OF R1 (V). DISPLAY OE " " OH (1) " " OH (2).
           STOP RUN.
