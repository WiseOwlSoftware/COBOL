*>--- conformance-case
*> id: variable_length_group_relation
*> rules: [GR-8.8.4.2.1-13, GR-8.8.4.2.17-p1, GR-8.8.4.2.17-p2,
*>    GR-8.8.4.2.1-p6, GR-8.5.1.11.2-p1, SR-8.5.1.11.3-p1,
*>    GR-14.6.9.3-p1, 2014-SR-8.8.4.1.1-12, 2014-GR-8.5.1.6.3.5.2-p2,
*>    2014-GR-8.5.1.9.1-p1, 2014-GR-8.8.4.1.1.13-p1,
*>    2014-GR-8.8.4.1.1.13-p2, 2014-GR-8.5.1.8.1-p1, 2014-GR-8.5.1.9-p2,
*>    2014-GR-8.5.1.9.2-p1, GR-14.6.9.3-p2, GR-8.5.1.12.2-p1,
*>    SR-8.5.1.12.1-p2, 2014-GR-8.5.1.6.3.5.2-p1]
*> accept: {from: 2014}
*> requires: [A.4.4, A.4.5]
*> source-format: free
*>---
      *> ISO 8.8.4.2.17 (kb/Work PB1467): "A comparison of two compatible groups, one or both of which is a
      *> variable-length group, proceeds from left to right as described under 8.8.4.2.7, Comparison of
      *> alphanumeric operands" except that corresponding dynamic-length items compare at their CURRENT length
      *> (8.5.1.10.4) and corresponding tables compare element by element, the larger table's remaining elements
      *> against spaces (14.6.9.3). Each expected line is that rule applied by hand. Before PB1467 every one of
      *> these relations aborted the run unit ("whole-group image of G1 with a dynamic-length / dynamic-capacity
      *> member") - a variable-length group has no single image.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARIABLE-LENGTH-GROUP-RELATION.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
*> The sequence is named, so no order rests on the native one.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
SPECIAL-NAMES.
    ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 G1A PIC X(2) VALUE "AB".
          05 G1D PIC X DYNAMIC LENGTH.
          05 G1C PIC X(2) VALUE "ZZ".
       01 G2.
          05 G2A PIC X(2) VALUE "AB".
          05 G2D PIC X DYNAMIC LENGTH.
          05 G2C PIC X(2) VALUE "ZZ".
       01 V1.
          05 VA PIC X(2) VALUE "AB".
          05 VT PIC X(2) OCCURS DYNAMIC CAPACITY IN VC FROM 0 TO 5.
          05 VZ PIC X VALUE "Z".
       01 F1.
          05 FA PIC X(2) VALUE "AB".
          05 FT PIC X(2) OCCURS 3.
          05 FZ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
      *>   Two dynamic-length items at their current lengths: "HELLO" = "HELLO".
           MOVE "HELLO" TO G1D G2D
           IF G1 = G2 DISPLAY "D1 EQ" ELSE DISPLAY "D1 NE" END-IF
      *>   "HELLO" < "HELLP" at the fifth character.
           MOVE "HELLP" TO G2D
           IF G1 < G2 DISPLAY "D2 LT" ELSE DISPLAY "D2 GE" END-IF
      *>   "HELLO" against "HELL" extended with a space: "O" > " ", so G1 > G2 and not equal - the
      *>   contiguous images ("ABHELLOZZ" / "ABHELLZZ") would have said the opposite at the fifth position.
           MOVE "HELL" TO G2D
           IF G1 > G2 DISPLAY "D3 GT" ELSE DISPLAY "D3 LE" END-IF
           IF G1 NOT = G2 DISPLAY "D4 NE" ELSE DISPLAY "D4 EQ" END-IF
      *>   Equal components, so the fixed material after them decides: "ZY" < "ZZ".
           MOVE "HELL" TO G1D
           MOVE "ZY" TO G1C
           IF G1 < G2 DISPLAY "D5 LT" ELSE DISPLAY "D5 GE" END-IF
      *>   A dynamic-capacity table (capacity 2) against the corresponding fixed table (3 occurrences):
      *>   "CDEF" against "CDEF" + a space-filled third element - equal (14.6.9.3 compares it with spaces).
           MOVE "CD" TO VT(1) FT(1)
           MOVE "EF" TO VT(2) FT(2)
           MOVE SPACES TO FT(3)
           IF V1 = F1 DISPLAY "T1 EQ" ELSE DISPLAY "T1 NE" END-IF
      *>   The fixed table's third element "AA" against spaces: V1 < F1, in either operand order.
           MOVE "AA" TO FT(3)
           IF V1 < F1 DISPLAY "T2 LT" ELSE DISPLAY "T2 GE" END-IF
           IF F1 > V1 DISPLAY "T3 GT" ELSE DISPLAY "T3 LE" END-IF
      *>   Tables equal again; the trailing fixed item decides: "Y" < "Z".
           MOVE SPACES TO FT(3)
           MOVE "Y" TO VZ
           IF V1 < F1 DISPLAY "T4 LT" ELSE DISPLAY "T4 GE" END-IF
      *>   "Proceeds from left to right": of two unequal items the earlier one decides. The dynamic-length items
      *>   ("HELLO" < "HELLP") stand before the last fixed ones ("ZZ" > "ZY"): G1 < G2.
           MOVE "HELLO" TO G1D MOVE "HELLP" TO G2D
           MOVE "ZZ" TO G1C MOVE "ZY" TO G2C
           IF G1 < G2 DISPLAY "O1 LT" ELSE DISPLAY "O1 GE" END-IF
      *>   The first fixed items ("AB" < "AC") stand before the dynamic-length ones ("HELLP" > "HELLO"): G1 < G2.
           MOVE "AC" TO G2A
           MOVE "HELLP" TO G1D MOVE "HELLO" TO G2D
           MOVE "ZZ" TO G2C
           IF G1 < G2 DISPLAY "O2 LT" ELSE DISPLAY "O2 GE" END-IF
      *>   The first elements of the tables ("CC" < "CD") stand before the last items ("Z" > "Y"): V1 < F1.
      *>   O1 and O3 fail if all the fixed items are compared first, O2 if all the dynamic ones are, and all three if
      *>   the last unequal item decides.
           MOVE "CC" TO VT(1)
           MOVE "Z" TO VZ MOVE "Y" TO FZ
           IF V1 < F1 DISPLAY "O3 LT" ELSE DISPLAY "O3 GE" END-IF
           STOP RUN.
