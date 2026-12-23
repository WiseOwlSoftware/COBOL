      *>--- conformance-case
      *> id: pb8452_bit_element_inside_a_byte
      *> rules: [GR-14.9.20.4-4, GR-14.9.20.4-5, GR-14.7.6-4,
      *>    GR-8.5.1.6.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8452: INITIALIZE and MOVE CORRESPONDING of a
      *> subscripted element of usage bit that does not start at the
      *> first bit of a byte.
      *>
      *> ISO 14.9.20.4 GR4: the effect is "as though a series of
      *> implicit MOVE or SET statements, each of which has an
      *> elementary data item as its receiving operand, were
      *> executed", so only the bits of the element named change. ISO
      *> 8.5.1.6.3 puts a bit item that follows a bit item of the same
      *> level "at the next bit position in storage", so element 2 of
      *> F is the second bit of the byte, and element 2 of G starts at
      *> the eighth. A compiler that finds an element by the byte it
      *> is in changes other bits.
      *>
      *> 1  elements 2 and 7 of eight one-bit elements.
      *> 2  a 7-bit group element.
      *> 3  an element of a table in that group, the last before Z.
      *> 4  ALL TO VALUE: E has a VALUE, H has none and keeps its
      *>    content.
      *> 5  MOVE CORRESPONDING to the group element: E corresponds; H
      *>    has an OCCURS clause and takes no part (14.7.6).
      *> 6  MOVE CORRESPONDING from the group element.
      *> 7  the whole record, B"1" extended with zero bits in each
      *>    item.
      *>
      *> The record is in turn a formal parameter, a plain one, an
      *> external one, one whose address is taken, a based one, one
      *> with a REDEFINES, and an argument passed BY REFERENCE.
      *> Subscripts are literals in some and data items in the others.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8452A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1.
          05 F PIC 1 USAGE BIT OCCURS 8.
          05 X PIC X.
       01 P2.
          05 G OCCURS 3 GROUP-USAGE BIT.
             10 E PIC 1(3) VALUE B"101".
             10 H PIC 1(2) OCCURS 2.
          05 Z PIC 1(3) USAGE BIT.
       01 E1 EXTERNAL.
          05 F PIC 1 USAGE BIT OCCURS 8.
          05 X PIC X.
       01 E2 EXTERNAL.
          05 G OCCURS 3 GROUP-USAGE BIT.
             10 E PIC 1(3) VALUE B"101".
             10 H PIC 1(2) OCCURS 2.
          05 Z PIC 1(3) USAGE BIT.
       01 A1.
          05 F PIC 1 USAGE BIT OCCURS 8.
          05 X PIC X.
       01 A2.
          05 G OCCURS 3 GROUP-USAGE BIT.
             10 E PIC 1(3) VALUE B"101".
             10 H PIC 1(2) OCCURS 2.
          05 Z PIC 1(3) USAGE BIT.
       01 B1 BASED.
          05 F PIC 1 USAGE BIT OCCURS 8.
          05 X PIC X.
       01 B2 BASED.
          05 G OCCURS 3 GROUP-USAGE BIT.
             10 E PIC 1(3) VALUE B"101".
             10 H PIC 1(2) OCCURS 2.
          05 Z PIC 1(3) USAGE BIT.
       01 R1.
          05 F PIC 1 USAGE BIT OCCURS 8.
          05 X PIC X.
       01 R1R REDEFINES R1 PIC X(2).
       01 R2.
          05 G OCCURS 3 GROUP-USAGE BIT.
             10 E PIC 1(3) VALUE B"101".
             10 H PIC 1(2) OCCURS 2.
          05 Z PIC 1(3) USAGE BIT.
       01 R2R REDEFINES R2 PIC X(3).
       01 C1.
          05 F PIC 1 USAGE BIT OCCURS 8.
          05 X PIC X.
       01 C2.
          05 G OCCURS 3 GROUP-USAGE BIT.
             10 E PIC 1(3) VALUE B"101".
             10 H PIC 1(2) OCCURS 2.
          05 Z PIC 1(3) USAGE BIT.
       01 SR.
          05 SG OCCURS 2 GROUP-USAGE BIT.
             10 E PIC 1(3).
             10 H PIC 1(2) OCCURS 2.
       01 PT USAGE POINTER.
       01 V PIC 9.
       01 W PIC S9(4) USAGE COMP.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           ALLOCATE B1. ALLOCATE B2.
           SET PT TO ADDRESS OF A1. SET PT TO ADDRESS OF A2.
           CALL "PB8452B" USING C1 C2.
           DISPLAY "PLAIN".
           MOVE ALL "?" TO X OF P1.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 8
              MOVE B"1" TO F OF P1 (N)
           END-PERFORM.
           INITIALIZE F OF P1 (2).
           INITIALIZE F OF P1 (7) REPLACING BOOLEAN BY B"0".
           DISPLAY "1 " F OF P1 (1) F OF P1 (2) F OF P1 (3)
               F OF P1 (4) F OF P1 (5) F OF P1 (6)
               F OF P1 (7) F OF P1 (8) X OF P1.
           MOVE B"1111111" TO G OF P2 (1) G OF P2 (2)
               G OF P2 (3). MOVE B"111" TO Z OF P2.
           INITIALIZE G OF P2 (2).
           DISPLAY "2 " G OF P2 (1) " " G OF P2 (2) " "
               G OF P2 (3) " " Z OF P2.
           MOVE B"1111111" TO G OF P2 (1) G OF P2 (2)
               G OF P2 (3). MOVE B"111" TO Z OF P2.
           INITIALIZE H OF P2 (3 2).
           DISPLAY "3 " G OF P2 (1) " " G OF P2 (2) " "
               G OF P2 (3) " " Z OF P2.
           INITIALIZE G OF P2 (3) ALL TO VALUE.
           DISPLAY "4 " G OF P2 (1) " " G OF P2 (2) " "
               G OF P2 (3) " " Z OF P2.
           MOVE B"0100110" TO SG (2).
           MOVE CORRESPONDING SG (2) TO G OF P2 (2).
           DISPLAY "5 " G OF P2 (1) " " G OF P2 (2) " "
               G OF P2 (3) " " Z OF P2.
           MOVE CORRESPONDING G OF P2 (3) TO SG (2).
           DISPLAY "6 " SG (2).
           INITIALIZE P2 REPLACING BOOLEAN DATA BY B"1".
           DISPLAY "7 " G OF P2 (1) " " G OF P2 (2) " "
               G OF P2 (3) " " Z OF P2.
           DISPLAY "EXTERNAL".
           MOVE ALL "?" TO X OF E1.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 8
              MOVE B"1" TO F OF E1 (N)
           END-PERFORM.
           MOVE 2 TO V.
           INITIALIZE F OF E1 (V).
           MOVE 7 TO V.
           INITIALIZE F OF E1 (V) REPLACING BOOLEAN BY B"0".
           DISPLAY "1 " F OF E1 (1) F OF E1 (2) F OF E1 (3)
               F OF E1 (4) F OF E1 (5) F OF E1 (6)
               F OF E1 (7) F OF E1 (8) X OF E1.
           MOVE B"1111111" TO G OF E2 (1) G OF E2 (2)
               G OF E2 (3). MOVE B"111" TO Z OF E2.
           MOVE 2 TO V.
           INITIALIZE G OF E2 (V).
           DISPLAY "2 " G OF E2 (1) " " G OF E2 (2) " "
               G OF E2 (3) " " Z OF E2.
           MOVE B"1111111" TO G OF E2 (1) G OF E2 (2)
               G OF E2 (3). MOVE B"111" TO Z OF E2.
           MOVE 3 TO V. MOVE 2 TO W.
           INITIALIZE H OF E2 (V W).
           DISPLAY "3 " G OF E2 (1) " " G OF E2 (2) " "
               G OF E2 (3) " " Z OF E2.
           MOVE 3 TO V.
           INITIALIZE G OF E2 (V) ALL TO VALUE.
           DISPLAY "4 " G OF E2 (1) " " G OF E2 (2) " "
               G OF E2 (3) " " Z OF E2.
           MOVE B"0100110" TO SG (2).
           MOVE 2 TO V.
           MOVE CORRESPONDING SG (2) TO G OF E2 (V).
           DISPLAY "5 " G OF E2 (1) " " G OF E2 (2) " "
               G OF E2 (3) " " Z OF E2.
           MOVE 3 TO V.
           MOVE CORRESPONDING G OF E2 (V) TO SG (2).
           DISPLAY "6 " SG (2).
           INITIALIZE E2 REPLACING BOOLEAN DATA BY B"1".
           DISPLAY "7 " G OF E2 (1) " " G OF E2 (2) " "
               G OF E2 (3) " " Z OF E2.
           DISPLAY "ADDRESS OF".
           MOVE ALL "?" TO X OF A1.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 8
              MOVE B"1" TO F OF A1 (N)
           END-PERFORM.
           INITIALIZE F OF A1 (2).
           INITIALIZE F OF A1 (7) REPLACING BOOLEAN BY B"0".
           DISPLAY "1 " F OF A1 (1) F OF A1 (2) F OF A1 (3)
               F OF A1 (4) F OF A1 (5) F OF A1 (6)
               F OF A1 (7) F OF A1 (8) X OF A1.
           MOVE B"1111111" TO G OF A2 (1) G OF A2 (2)
               G OF A2 (3). MOVE B"111" TO Z OF A2.
           INITIALIZE G OF A2 (2).
           DISPLAY "2 " G OF A2 (1) " " G OF A2 (2) " "
               G OF A2 (3) " " Z OF A2.
           MOVE B"1111111" TO G OF A2 (1) G OF A2 (2)
               G OF A2 (3). MOVE B"111" TO Z OF A2.
           INITIALIZE H OF A2 (3 2).
           DISPLAY "3 " G OF A2 (1) " " G OF A2 (2) " "
               G OF A2 (3) " " Z OF A2.
           INITIALIZE G OF A2 (3) ALL TO VALUE.
           DISPLAY "4 " G OF A2 (1) " " G OF A2 (2) " "
               G OF A2 (3) " " Z OF A2.
           MOVE B"0100110" TO SG (2).
           MOVE CORRESPONDING SG (2) TO G OF A2 (2).
           DISPLAY "5 " G OF A2 (1) " " G OF A2 (2) " "
               G OF A2 (3) " " Z OF A2.
           MOVE CORRESPONDING G OF A2 (3) TO SG (2).
           DISPLAY "6 " SG (2).
           INITIALIZE A2 REPLACING BOOLEAN DATA BY B"1".
           DISPLAY "7 " G OF A2 (1) " " G OF A2 (2) " "
               G OF A2 (3) " " Z OF A2.
           DISPLAY "BASED".
           MOVE ALL "?" TO X OF B1.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 8
              MOVE B"1" TO F OF B1 (N)
           END-PERFORM.
           MOVE 2 TO V.
           INITIALIZE F OF B1 (V).
           MOVE 7 TO V.
           INITIALIZE F OF B1 (V) REPLACING BOOLEAN BY B"0".
           DISPLAY "1 " F OF B1 (1) F OF B1 (2) F OF B1 (3)
               F OF B1 (4) F OF B1 (5) F OF B1 (6)
               F OF B1 (7) F OF B1 (8) X OF B1.
           MOVE B"1111111" TO G OF B2 (1) G OF B2 (2)
               G OF B2 (3). MOVE B"111" TO Z OF B2.
           MOVE 2 TO V.
           INITIALIZE G OF B2 (V).
           DISPLAY "2 " G OF B2 (1) " " G OF B2 (2) " "
               G OF B2 (3) " " Z OF B2.
           MOVE B"1111111" TO G OF B2 (1) G OF B2 (2)
               G OF B2 (3). MOVE B"111" TO Z OF B2.
           MOVE 3 TO V. MOVE 2 TO W.
           INITIALIZE H OF B2 (V W).
           DISPLAY "3 " G OF B2 (1) " " G OF B2 (2) " "
               G OF B2 (3) " " Z OF B2.
           MOVE 3 TO V.
           INITIALIZE G OF B2 (V) ALL TO VALUE.
           DISPLAY "4 " G OF B2 (1) " " G OF B2 (2) " "
               G OF B2 (3) " " Z OF B2.
           MOVE B"0100110" TO SG (2).
           MOVE 2 TO V.
           MOVE CORRESPONDING SG (2) TO G OF B2 (V).
           DISPLAY "5 " G OF B2 (1) " " G OF B2 (2) " "
               G OF B2 (3) " " Z OF B2.
           MOVE 3 TO V.
           MOVE CORRESPONDING G OF B2 (V) TO SG (2).
           DISPLAY "6 " SG (2).
           INITIALIZE B2 REPLACING BOOLEAN DATA BY B"1".
           DISPLAY "7 " G OF B2 (1) " " G OF B2 (2) " "
               G OF B2 (3) " " Z OF B2.
           DISPLAY "REDEFINES".
           MOVE ALL "?" TO X OF R1.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 8
              MOVE B"1" TO F OF R1 (N)
           END-PERFORM.
           INITIALIZE F OF R1 (2).
           INITIALIZE F OF R1 (7) REPLACING BOOLEAN BY B"0".
           DISPLAY "1 " F OF R1 (1) F OF R1 (2) F OF R1 (3)
               F OF R1 (4) F OF R1 (5) F OF R1 (6)
               F OF R1 (7) F OF R1 (8) X OF R1.
           MOVE B"1111111" TO G OF R2 (1) G OF R2 (2)
               G OF R2 (3). MOVE B"111" TO Z OF R2.
           INITIALIZE G OF R2 (2).
           DISPLAY "2 " G OF R2 (1) " " G OF R2 (2) " "
               G OF R2 (3) " " Z OF R2.
           MOVE B"1111111" TO G OF R2 (1) G OF R2 (2)
               G OF R2 (3). MOVE B"111" TO Z OF R2.
           INITIALIZE H OF R2 (3 2).
           DISPLAY "3 " G OF R2 (1) " " G OF R2 (2) " "
               G OF R2 (3) " " Z OF R2.
           INITIALIZE G OF R2 (3) ALL TO VALUE.
           DISPLAY "4 " G OF R2 (1) " " G OF R2 (2) " "
               G OF R2 (3) " " Z OF R2.
           MOVE B"0100110" TO SG (2).
           MOVE CORRESPONDING SG (2) TO G OF R2 (2).
           DISPLAY "5 " G OF R2 (1) " " G OF R2 (2) " "
               G OF R2 (3) " " Z OF R2.
           MOVE CORRESPONDING G OF R2 (3) TO SG (2).
           DISPLAY "6 " SG (2).
           INITIALIZE R2 REPLACING BOOLEAN DATA BY B"1".
           DISPLAY "7 " G OF R2 (1) " " G OF R2 (2) " "
               G OF R2 (3) " " Z OF R2.
           DISPLAY "BY REFERENCE".
           MOVE ALL "?" TO X OF C1.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 8
              MOVE B"1" TO F OF C1 (N)
           END-PERFORM.
           MOVE 2 TO V.
           INITIALIZE F OF C1 (V).
           MOVE 7 TO V.
           INITIALIZE F OF C1 (V) REPLACING BOOLEAN BY B"0".
           DISPLAY "1 " F OF C1 (1) F OF C1 (2) F OF C1 (3)
               F OF C1 (4) F OF C1 (5) F OF C1 (6)
               F OF C1 (7) F OF C1 (8) X OF C1.
           MOVE B"1111111" TO G OF C2 (1) G OF C2 (2)
               G OF C2 (3). MOVE B"111" TO Z OF C2.
           MOVE 2 TO V.
           INITIALIZE G OF C2 (V).
           DISPLAY "2 " G OF C2 (1) " " G OF C2 (2) " "
               G OF C2 (3) " " Z OF C2.
           MOVE B"1111111" TO G OF C2 (1) G OF C2 (2)
               G OF C2 (3). MOVE B"111" TO Z OF C2.
           MOVE 3 TO V. MOVE 2 TO W.
           INITIALIZE H OF C2 (V W).
           DISPLAY "3 " G OF C2 (1) " " G OF C2 (2) " "
               G OF C2 (3) " " Z OF C2.
           MOVE 3 TO V.
           INITIALIZE G OF C2 (V) ALL TO VALUE.
           DISPLAY "4 " G OF C2 (1) " " G OF C2 (2) " "
               G OF C2 (3) " " Z OF C2.
           MOVE B"0100110" TO SG (2).
           MOVE 2 TO V.
           MOVE CORRESPONDING SG (2) TO G OF C2 (V).
           DISPLAY "5 " G OF C2 (1) " " G OF C2 (2) " "
               G OF C2 (3) " " Z OF C2.
           MOVE 3 TO V.
           MOVE CORRESPONDING G OF C2 (V) TO SG (2).
           DISPLAY "6 " SG (2).
           INITIALIZE C2 REPLACING BOOLEAN DATA BY B"1".
           DISPLAY "7 " G OF C2 (1) " " G OF C2 (2) " "
               G OF C2 (3) " " Z OF C2.
           STOP RUN.
       END PROGRAM PB8452A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8452B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SR.
          05 SG OCCURS 2 GROUP-USAGE BIT.
             10 E PIC 1(3).
             10 H PIC 1(2) OCCURS 2.
       01 V PIC 9.
       01 W PIC S9(4) USAGE COMP.
       01 N PIC 99.
       LINKAGE SECTION.
       01 L1.
          05 F PIC 1 USAGE BIT OCCURS 8.
          05 X PIC X.
       01 L2.
          05 G OCCURS 3 GROUP-USAGE BIT.
             10 E PIC 1(3) VALUE B"101".
             10 H PIC 1(2) OCCURS 2.
          05 Z PIC 1(3) USAGE BIT.
       PROCEDURE DIVISION USING L1 L2.
       SUB-P.
           DISPLAY "LINKAGE".
           MOVE ALL "?" TO X OF L1.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 8
              MOVE B"1" TO F OF L1 (N)
           END-PERFORM.
           MOVE 2 TO V.
           INITIALIZE F OF L1 (V).
           MOVE 7 TO V.
           INITIALIZE F OF L1 (V) REPLACING BOOLEAN BY B"0".
           DISPLAY "1 " F OF L1 (1) F OF L1 (2) F OF L1 (3)
               F OF L1 (4) F OF L1 (5) F OF L1 (6)
               F OF L1 (7) F OF L1 (8) X OF L1.
           MOVE B"1111111" TO G OF L2 (1) G OF L2 (2)
               G OF L2 (3). MOVE B"111" TO Z OF L2.
           MOVE 2 TO V.
           INITIALIZE G OF L2 (V).
           DISPLAY "2 " G OF L2 (1) " " G OF L2 (2) " "
               G OF L2 (3) " " Z OF L2.
           MOVE B"1111111" TO G OF L2 (1) G OF L2 (2)
               G OF L2 (3). MOVE B"111" TO Z OF L2.
           MOVE 3 TO V. MOVE 2 TO W.
           INITIALIZE H OF L2 (V W).
           DISPLAY "3 " G OF L2 (1) " " G OF L2 (2) " "
               G OF L2 (3) " " Z OF L2.
           MOVE 3 TO V.
           INITIALIZE G OF L2 (V) ALL TO VALUE.
           DISPLAY "4 " G OF L2 (1) " " G OF L2 (2) " "
               G OF L2 (3) " " Z OF L2.
           MOVE B"0100110" TO SG (2).
           MOVE 2 TO V.
           MOVE CORRESPONDING SG (2) TO G OF L2 (V).
           DISPLAY "5 " G OF L2 (1) " " G OF L2 (2) " "
               G OF L2 (3) " " Z OF L2.
           MOVE 3 TO V.
           MOVE CORRESPONDING G OF L2 (V) TO SG (2).
           DISPLAY "6 " SG (2).
           INITIALIZE L2 REPLACING BOOLEAN DATA BY B"1".
           DISPLAY "7 " G OF L2 (1) " " G OF L2 (2) " "
               G OF L2 (3) " " Z OF L2.
           EXIT PROGRAM.
       END PROGRAM PB8452B.
