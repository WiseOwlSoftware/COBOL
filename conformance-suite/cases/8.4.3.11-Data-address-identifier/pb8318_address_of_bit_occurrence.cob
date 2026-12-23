      *>--- conformance-case
      *> id: pb8318_address_of_bit_occurrence
      *> rules: [GR-8.4.3.11.4-1, SR-8.4.3.11.3-4, GR-8.5.1.6.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the bits of an alphanumeric character depend on the
      *> implementor's coded character set (§2023:8.1.3.2 GR1).
      *>
      *> kb/Work PB8318: the address of an occurrence of a bit table.
      *>
      *> ISO 8.4.3.11.4 GR1: the data-address-identifier "contains the
      *> address of identifier-1". 8.5.1.6.3 puts each occurrence of
      *> B PIC 1(4) USAGE BIT OCCURS 6 at the next bit position, so B (1),
      *> B (3) and B (5) begin the second, third and fourth characters of T.
      *> An address that counts a byte for each occurrence is that of a later
      *> character, or lies past the record.
      *>
      *> G is a BC DE FG HI: GB (1, 5) begins C, GB (2, 1) F, GB (2, 5) G,
      *> bit 9 of GC (2) begins I, GC (1) D. NN (2) (2:1) is the fourth
      *> national character. The called program shows the bits of the
      *> occurrence passed by reference (c and d both have 0110) and makes them
      *> 1111: 11110011 and 11110100, whose bits B then shows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8318AD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 A PIC X.
          05 B PIC 1(4) USAGE BIT OCCURS 6.
          05 C PIC X.
       01 G.
          05 GX PIC X.
          05 GT OCCURS 2.
             10 GB PIC 1(2) USAGE BIT OCCURS 8.
             10 GC PIC 1(16) USAGE BIT.
       01 NT.
          05 NN PIC N(2) OCCURS 3.
       01 P USAGE POINTER.
       01 BV PIC X BASED.
       01 BN PIC N BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "abcde" TO T. MOVE "aBCDEFGHI" TO G.
           SET P TO ADDRESS OF B (1). PERFORM SH.
           SET P TO ADDRESS OF B (3). PERFORM SH.
           SET P TO ADDRESS OF B (2 + 3). PERFORM SH.
           SET P TO ADDRESS OF GB (1, 5). PERFORM SH.
           SET P TO ADDRESS OF GB (2, 1). PERFORM SH.
           SET P TO ADDRESS OF GB (2, 5). PERFORM SH.
           SET P TO ADDRESS OF GC (2) (9:8). PERFORM SH.
           SET P TO ADDRESS OF GC (1). PERFORM SH.
           MOVE N"abcdef" TO NT.
           SET P TO ADDRESS OF NN (2) (2:1).
           SET ADDRESS OF BN TO P. DISPLAY BN.
           CALL "PB8318ADS" USING B (3).
           CALL "PB8318ADS" USING B (5).
           DISPLAY A " " B (1) B (2) " " B (3) B (4) " " B (5) B (6)
               " " C " " G.
           STOP RUN.
       SH. SET ADDRESS OF BV TO P. DISPLAY BV.
       END PROGRAM PB8318AD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8318ADS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION USING L.
       P. DISPLAY L. MOVE B"1111" TO L. GOBACK.
       END PROGRAM PB8318ADS.
