*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: float_compare
*> rules: [GR-8.8.4.2.1-1]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTCMP.
      *> float vs fixed-point (algebraic value, §2023:8.8.4.2.4) and float vs integer.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F USAGE FLOAT-LONG.
       01 WS-X PIC S9(3)V99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 10.5 TO WS-F.
           MOVE 10.50 TO WS-X.
           IF WS-F = WS-X
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF.
           IF WS-F > 10
               DISPLAY "GT"
           ELSE
               DISPLAY "LE"
           END-IF.
           GOBACK.
END PROGRAM FLTCMP.
*>--- test
*> id: strong_group_element_order
*> rules: [GR-8.8.4.2.1-12]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.12 (kb/Work PB1469): two strongly-typed group items compare ELEMENT BY ELEMENT - "each
      *> elementary item of the first operand is compared with the corresponding elementary item of the second
      *> operand, in accordance with the rules for comparison of elementary items and in the order in which the
      *> elementary items are specified", until a pair is unequal. Each expected line is that rule applied by
      *> hand: a numeric pair by ALGEBRAIC value (8.8.4.2.4 - a FLOAT, a SIGN SEPARATE and a PACKED-DECIMAL leaf
      *> alike), a character pair by 8.8.4.2.7/.9, a pointer pair for equality only (8.8.4.2.3 SR4, 8.8.4.2.16),
      *> and an OCCURS DEPENDING table over its current occurrences only (13.18.38.4 GR8). Before PB1469 the
      *> relation was a whole-group IMAGE comparison: F1/F3 printed GE/LE (a float image does not order
      *> algebraically), every signed-leaf ordering was refused COBOL0899, and P1 = P2 aborted the run unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRONG-GROUP-ELEMENT-ORDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F-T TYPEDEF STRONG.
          05 FX USAGE FLOAT-LONG.
       01 FA TYPE F-T.
       01 FB TYPE F-T.
       01 S-T TYPEDEF STRONG.
          05 SX PIC S9(3).
       01 SA TYPE S-T.
       01 SB TYPE S-T.
       01 M-T TYPEDEF STRONG.
          05 MA PIC X(2).
          05 MS PIC S9(3) SIGN LEADING SEPARATE.
          05 MF USAGE FLOAT-SHORT.
          05 MG.
             10 MN PIC N(2).
             10 MT PIC S9(2) USAGE PACKED-DECIMAL OCCURS 2.
       01 A TYPE M-T.
       01 B TYPE M-T.
       01 P-T TYPEDEF STRONG.
          05 PX USAGE PROGRAM-POINTER.
          05 PY PIC X.
       01 P1 TYPE P-T.
       01 P2 TYPE P-T.
       01 O-T TYPEDEF STRONG.
          05 OC PIC 9.
          05 OX PIC X OCCURS 1 TO 3 DEPENDING ON OC.
       01 C TYPE O-T.
       01 D TYPE O-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
      *>   -5 < 3 and -2 > -300 algebraically (8.8.4.2.4).
           MOVE -5 TO FX OF FA
           MOVE 3 TO FX OF FB
           IF FA < FB DISPLAY "F1 LT" ELSE DISPLAY "F1 GE" END-IF
           MOVE -2 TO FX OF FA
           MOVE -300 TO FX OF FB
           IF FA > FB DISPLAY "F3 GT" ELSE DISPLAY "F3 LE" END-IF
           MOVE -5 TO SX OF SA
           MOVE 3 TO SX OF SB
           IF SA < SB DISPLAY "S1 LT" ELSE DISPLAY "S1 GE" END-IF
      *>   MA equal, so MS decides: -7 < 2.
           MOVE "AB" TO MA OF A MA OF B
           MOVE -7 TO MS OF A
           MOVE 2 TO MS OF B
           IF A < B DISPLAY "M1 LT" ELSE DISPLAY "M1 GE" END-IF
           IF A >= B DISPLAY "M2 GE" ELSE DISPLAY "M2 LT" END-IF
      *>   Everything equal up to MT(2): -3 < 4 decides.
           MOVE 2 TO MS OF A
           MOVE 1.5 TO MF OF A MF OF B
           MOVE N"XY" TO MN OF A MN OF B
           MOVE 5 TO MT OF A (1) MT OF B (1)
           MOVE -3 TO MT OF A (2)
           MOVE 4 TO MT OF B (2)
           IF A < B DISPLAY "M3 LT" ELSE DISPLAY "M3 GE" END-IF
           IF A = B DISPLAY "M4 EQ" ELSE DISPLAY "M4 NE" END-IF
      *>   All pairs equal: equal, <=, not >, and an EVALUATE pairing (14.9.13.4 GR2).
           MOVE 4 TO MT OF A (2)
           IF A = B DISPLAY "M5 EQ" ELSE DISPLAY "M5 NE" END-IF
           IF A <= B DISPLAY "M6 LE" ELSE DISPLAY "M6 GT" END-IF
           IF A > B DISPLAY "M7 GT" ELSE DISPLAY "M7 LE" END-IF
           EVALUATE A
               WHEN B DISPLAY "M8 EQ"
               WHEN OTHER DISPLAY "M8 NE"
           END-EVALUATE
      *>   Both program-pointers hold their initial NULL: equal; then PY differs.
           IF P1 = P2 DISPLAY "P1 EQ" ELSE DISPLAY "P1 NE" END-IF
           MOVE "Z" TO PY OF P1
           IF P1 NOT = P2 DISPLAY "P2 NE" ELSE DISPLAY "P2 EQ" END-IF
      *>   Two current occurrences each: "B" < "C" at OX(2); OX(3) of C is not compared.
           MOVE 2 TO OC OF C OC OF D
           MOVE "A" TO OX OF C (1) OX OF D (1)
           MOVE "B" TO OX OF C (2)
           MOVE "C" TO OX OF D (2)
           MOVE "Z" TO OX OF C (3)
           IF C < D DISPLAY "O1 LT" ELSE DISPLAY "O1 GE" END-IF
           MOVE "C" TO OX OF C (2)
           IF C = D DISPLAY "O2 EQ" ELSE DISPLAY "O2 NE" END-IF
      *>   The DEPENDING items are compared first (they precede the table, 13.18.38.3 SR20): 3 > 2.
           MOVE 3 TO OC OF C
           IF C > D DISPLAY "O3 GT" ELSE DISPLAY "O3 LE" END-IF
           GOBACK.
END PROGRAM STRONG-GROUP-ELEMENT-ORDER.
*>--- test
*> id: pb1467-variable-length-group-incompatible-relation
*> rules: [GR-8.8.4.2.1-13]
*> portable: unverified
*>---
      *> ISO 8.5.1.12.1 - "a variable-length group is not equivalent to an alphanumeric data item and may not
      *> undergo a comparison or a move operation, in either direction, explicitly or otherwise, unless the other
      *> operand is a compatible group." X1 is an elementary item, so the relation is refused (COBOL2492); before
      *> kb/Work PB1467 it compiled clean and aborted the run unit on a whole-group image G1 does not have. (A
      *> variable-length group is declarable only from COBOL-2014 - DYNAMIC LENGTH, 13.18.19.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1467-VLG-BAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 G1A PIC X(2) VALUE "AB".
          05 G1D PIC X DYNAMIC LENGTH.
       01 X1 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF G1 = X1 DISPLAY "Y" ELSE DISPLAY "N" END-IF
           STOP RUN.
*>--- test
*> id: variable_length_group_relation
*> rules: [GR-8.8.4.2.1-13]
*> accept: [2014]
*> portable: unverified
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
           GOBACK.
END PROGRAM VARIABLE-LENGTH-GROUP-RELATION.
*>--- test
*> id: boolean_ops
*> rules: [GR-8.8.4.2.1-4, GR-8.8.4.3.4-1, SR-14.9.8.3-2, GR-14.9.8.4-3, FMT-8.8.4.3.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:8.7.2 / §2023:8.8.2 / §2023:14.9.8 Format 2 — COBOL-2002 BOOLEAN OPERATORS B-AND / B-OR / B-XOR / B-NOT.
      *> The operators combine boolean ('0'/'1') values positionwise (rule 9 right-zero-extension, rule 10
      *> result = the larger operand). Covers COMPUTE Format 2 — the canonical use, per the spec's Annex D.10
      *> examples — with nesting/precedence via parentheses and a figurative ALL B"…" operand, plus the SIMPLE
      *> boolean condition over a length-1 boolean item (§2023:8.8.4.3). The Annex A Table A.2 oracle:
      *> 1100 B-AND 0101 = 0100, B-OR = 1101, B-XOR = 1001, B-NOT 1100 = 0011.
      *> (The boolean RELATION and B-op condition forms — `IF (a B-AND b) = c` — are staged residue this
      *> increment; the operators work in COMPUTE, which needs no parentheses. DEVLOG 621.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEANOPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A       PIC 1(4) VALUE B"1100".
       01 B       PIC 1(4) VALUE B"0101".
       01 R       PIC 1(4).
       01 F       PIC 1 VALUE B"1".
       01 G       PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
       MAIN.
      *> COMPUTE Format 2 — the four operators against the Table A.2 oracle.
           COMPUTE R = A B-AND B.
           DISPLAY "AND=" R.
           COMPUTE R = A B-OR B.
           DISPLAY "OR=" R.
           COMPUTE R = A B-XOR B.
           DISPLAY "XOR=" R.
           COMPUTE R = B-NOT A.
           DISPLAY "NOT=" R.
      *> Nesting + precedence via parentheses: (1100 B-AND 0101)=0100, B-OR 0010 = 0110.
           COMPUTE R = (A B-AND B) B-OR B"0010".
           DISPLAY "NEST=" R.
      *> A figurative ALL B"1" operand materializes to the operand width (§2023:8.3.3.6.4 GR2): 1100 B-AND 1111 = 1100.
           COMPUTE R = A B-AND ALL B"1".
           DISPLAY "ALL=" R.
      *> The boolean RELATION (equality-only, §2023:8.8.4.2.2): a boolean expression compared to a boolean literal.
           IF A B-AND B = B"0100"
               DISPLAY "REL-EQ=YES"
           ELSE
               DISPLAY "REL-EQ=NO".
           IF A B-XOR B = B"1111"
               DISPLAY "REL-NE=YES"
           ELSE
               DISPLAY "REL-NE=NO".
      *> The SIMPLE boolean condition (§2023:8.8.4.3): a length-1 boolean item, a B-op expression, and B-NOT.
           IF F DISPLAY "F-ON" ELSE DISPLAY "F-OFF".
           IF G DISPLAY "G-ON" ELSE DISPLAY "G-OFF".
           IF F B-OR G DISPLAY "FG-OR-ON" ELSE DISPLAY "FG-OR-OFF".
           IF F B-AND G DISPLAY "FG-AND-ON" ELSE DISPLAY "FG-AND-OFF".
           IF B-NOT G DISPLAY "NOT-G-ON" ELSE DISPLAY "NOT-G-OFF".
           GOBACK.
END PROGRAM BOOLEANOPS.
*>--- test
*> id: l1c32_relation_national_mixed
*> rules: [GR-8.8.4.2.1-5, GR-8.8.4.2.1-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:8.8.4.2.1 5) 7) — national-national and national-alphanumeric/alphabetic relations
      *>
      *> THE RULES. §2023:8.8.4.2.1: "Comparisons are defined for the following:"
      *>   5) "Two operands of class national."
      *>   7) "Two operands of different classes where each operand is from the set of
      *>      classes alphanumeric, alphabetic, or national."
      *> and, same clause: "A national group item or a bit group item shall be treated as
      *> an elementary national data item" ... and "A class alphabetic operand shall be
      *> treated as though it were an operand of class alphanumeric."
      *> §2023:8.8.4.2.6: "The alphanumeric operand is treated as though it were converted and
      *> moved in accordance with the rules of the MOVE statement from an alphanumeric
      *> elementary data item to a temporary elementary data item of class national with
      *> the same length in terms of character positions as the alphanumeric operand."
      *> §2023:8.8.4.2.10 (standard comparison; no PROGRAM COLLATING SEQUENCE is declared and
      *> only SPACE and A-D are compared, ordered SPACE < A < B < C < D):
      *>   1) "The operand that contains the character that is positioned higher in the
      *>      national collating sequence is the greater operand."
      *>   2) "comparison proceeds as though the shorter operand were extended on the
      *>      right by sufficient national spaces".
      *>
      *> cite.py (NOTE PB1554: cite.py labels the unnumbered national-group sentence of
      *> §2023:8.8.4.2.1 as list item "13)"; it is the paragraph after item 13):
      *>   OK  §2023:8.8.4.2.1 GR5  (General)
      *>   OK  §2023:8.8.4.2.1 GR7  (General)
      *>   OK  §2023:8.8.4.2.1 GR13  (General)  [the group/alphabetic/national-group sentence]
      *>   OK  §2023:8.8.4.2.6   (Comparison of alphanumeric and national operands)
      *>   OK  §2023:8.8.4.2.10 GR1  (Standard comparison)
      *>   OK  §2023:8.8.4.2.10 GR2  (Standard comparison)
      *>
      *> Directory 2002: class national (PIC N, N"..", GROUP-USAGE NATIONAL) enters
      *> with ISO/IEC 1989:2002.
      *>
      *> DERIVATION of every expected line (T = condition true, F = false):
      *>  item 5 (national vs national)
      *>   R5-1 N3 "ABC" < N3D "ABD": 3rd C < D -> T
      *>   R5-2 N3 "ABC" = N5 "ABC  ": N3 extended by national spaces -> T
      *>   R5-3 N5 "ABC  " < N3D "ABD": N3D extended "ABD  ", 3rd C < D -> T
      *>   R5-4 national group NG ("AB") = N4 "AB  ": NG is elementary N(2),
      *>        extended "AB  " -> T
      *>   R5-5 NG "AB" < N3 "ABC": "AB " vs "ABC", SPACE < C -> T
      *>   R5-6 N3 > N5: equal -> F
      *>  item 7 (national vs alphanumeric / alphabetic)
      *>   R7-1 N3 "ABC" = X5 "ABC  ": X5 -> national "ABC  " (5 positions);
      *>        N3 extended -> T
      *>   R7-2 N3 "ABC" = A3 "ABC": A3 treated as alphanumeric -> national -> T
      *>   R7-3 X2 "AB" < N3 "ABC": national "AB" extended "AB " < "ABC" -> T
      *>   R7-4 NG "AB" = X2 "AB" -> T
      *>   R7-5 N3D "ABD" > X5 "ABC  ": 3rd D > C -> T
      *>   R7-6 A3 "ABC" = N3D "ABD" -> F
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C32B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N3           PIC N(3) VALUE N"ABC".
       01 N3D          PIC N(3) VALUE N"ABD".
       01 N4           PIC N(4) VALUE N"AB".
       01 N5           PIC N(5) VALUE N"ABC".
       01 NG           GROUP-USAGE NATIONAL.
          05 NG-1      PIC N(2) VALUE N"AB".
       01 A3           PIC A(3) VALUE "ABC".
       01 X2           PIC X(2) VALUE "AB".
       01 X5           PIC X(5) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N3 < N3D DISPLAY "R5-1 T" ELSE DISPLAY "R5-1 F".
           IF N3 = N5 DISPLAY "R5-2 T" ELSE DISPLAY "R5-2 F".
           IF N5 < N3D DISPLAY "R5-3 T" ELSE DISPLAY "R5-3 F".
           IF NG = N4 DISPLAY "R5-4 T" ELSE DISPLAY "R5-4 F".
           IF NG < N3 DISPLAY "R5-5 T" ELSE DISPLAY "R5-5 F".
           IF N3 > N5 DISPLAY "R5-6 T" ELSE DISPLAY "R5-6 F".
           IF N3 = X5 DISPLAY "R7-1 T" ELSE DISPLAY "R7-1 F".
           IF N3 = A3 DISPLAY "R7-2 T" ELSE DISPLAY "R7-2 F".
           IF X2 < N3 DISPLAY "R7-3 T" ELSE DISPLAY "R7-3 F".
           IF NG = X2 DISPLAY "R7-4 T" ELSE DISPLAY "R7-4 F".
           IF N3D > X5 DISPLAY "R7-5 T" ELSE DISPLAY "R7-5 F".
           IF A3 = N3D DISPLAY "R7-6 T" ELSE DISPLAY "R7-6 F".
           GOBACK.
END PROGRAM L1C32B.
*>--- test
*> id: pb1468-relation-numeric-not-integer
*> rules: [GR-8.8.4.2.1-6]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.1 defines a numeric operand against an alphanumeric one only as item 6, "Two operands where
      *> one is a numeric integer and the other is class alphanumeric or national", and 8.8.4.2.5: "The numeric
      *> integer operand shall be an integer literal or an integer numeric data item of usage display or
      *> national." NB is USAGE COMP, so the pair has no defined comparison (COBOL2532); before kb/Work PB1468
      *> it compiled clean and ran as a character comparison of NB's text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1468-NUM-NOT-INT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NB PIC 9(4) COMP VALUE 12.
       01 XA PIC X(4) VALUE "0012".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NB = XA DISPLAY "Y" ELSE DISPLAY "N" END-IF
           STOP RUN.
*>--- test
*> id: pb3691-abbreviated-integer-function
*> rules: [GR-8.8.4.2.1-6]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.5: "The numeric integer operand shall be an integer literal or an integer numeric data item of
      *> usage display or national." A numeric, integer or index FUNCTION-IDENTIFIER is neither: it is not a
      *> literal (8.4.3.2.1: it "references the unique data item that results from the evaluation of a function"),
      *> and 15.2 4), 5) and 6) state no usage for the item such a function returns, so it is not "of usage display
      *> or national" (docs/CONFORMANCE.md D-FNUSE; kb/Work PB3691, owner 2026-10-25: "Refuse it per the spec").
      *> The pair has no defined comparison (COBOL2532, as for a USAGE COMP item). Before kb/Work PB3691 it
      *> compiled clean and compared the function's literal-form text: N = 7 against "0007" answered not equal,
      *> where the same relation on the USAGE DISPLAY item N answers equal.
      *> Shape: an abbreviated combined relation (8.8.4.12.1): X = "0007" OR <function> stands for
      *> X = "0007" OR X = <function>.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3691R8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 X PIC X(4) VALUE "0007".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X = "0007" OR FUNCTION INTEGER(N) DISPLAY "EQ" ELSE DISPLAY "NE" END-IF
           STOP RUN.
*>--- test
*> id: pb3691-evaluate-integer-function-object
*> rules: [GR-8.8.4.2.1-6]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.5: "The numeric integer operand shall be an integer literal or an integer numeric data item of
      *> usage display or national." A numeric, integer or index FUNCTION-IDENTIFIER is neither: it is not a
      *> literal (8.4.3.2.1: it "references the unique data item that results from the evaluation of a function"),
      *> and 15.2 4), 5) and 6) state no usage for the item such a function returns, so it is not "of usage display
      *> or national" (docs/CONFORMANCE.md D-FNUSE; kb/Work PB3691, owner 2026-10-25: "Refuse it per the spec").
      *> The pair has no defined comparison (COBOL2532, as for a USAGE COMP item). Before kb/Work PB3691 it
      *> compiled clean and compared the function's literal-form text: N = 7 against "0007" answered not equal,
      *> where the same relation on the USAGE DISPLAY item N answers equal.
      *> Shape: an EVALUATE selection object (14.9.13.3 SR7 a): "valid operands for comparison ... in accordance
      *> with 8.8.4.2") that is an INTEGER function opposite the alphanumeric subject X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3691R5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 X PIC X(4) VALUE "0007".
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE X
               WHEN FUNCTION INTEGER(N) DISPLAY "WHEN"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb3691-perform-until-integer-function
*> rules: [GR-8.8.4.2.1-6]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.5: "The numeric integer operand shall be an integer literal or an integer numeric data item of
      *> usage display or national." A numeric, integer or index FUNCTION-IDENTIFIER is neither: it is not a
      *> literal (8.4.3.2.1: it "references the unique data item that results from the evaluation of a function"),
      *> and 15.2 4), 5) and 6) state no usage for the item such a function returns, so it is not "of usage display
      *> or national" (docs/CONFORMANCE.md D-FNUSE; kb/Work PB3691, owner 2026-10-25: "Refuse it per the spec").
      *> The pair has no defined comparison (COBOL2532, as for a USAGE COMP item). Before kb/Work PB3691 it
      *> compiled clean and compared the function's literal-form text: N = 7 against "0007" answered not equal,
      *> where the same relation on the USAGE DISPLAY item N answers equal.
      *> Shape: a PERFORM UNTIL condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3691R7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 X PIC X(4) VALUE "0007".
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM UNTIL X = FUNCTION INTEGER(N)
               CONTINUE
           END-PERFORM
           STOP RUN.
*>--- test
*> id: pb3691-relation-folded-length-function
*> rules: [GR-8.8.4.2.1-6]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.5: "The numeric integer operand shall be an integer literal or an integer numeric data item of
      *> usage display or national." A numeric, integer or index FUNCTION-IDENTIFIER is neither: it is not a
      *> literal (8.4.3.2.1: it "references the unique data item that results from the evaluation of a function"),
      *> and 15.2 4), 5) and 6) state no usage for the item such a function returns, so it is not "of usage display
      *> or national" (docs/CONFORMANCE.md D-FNUSE; kb/Work PB3691, owner 2026-10-25: "Refuse it per the spec").
      *> The pair has no defined comparison (COBOL2532, as for a USAGE COMP item). Before kb/Work PB3691 it
      *> compiled clean and compared the function's literal-form text: N = 7 against "0007" answered not equal,
      *> where the same relation on the USAGE DISPLAY item N answers equal.
      *> Shape: FUNCTION LENGTH(N), which the binder FOLDS to a number. It is still the function-identifier it
      *> folds (8.4.3.2.1), never "an integer literal".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3691R4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 X PIC X(4) VALUE "0007".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION LENGTH(N) = "4" DISPLAY "EQ" ELSE DISPLAY "NE" END-IF
           STOP RUN.
*>--- test
*> id: pb3691-relation-integer-function-literal
*> rules: [GR-8.8.4.2.1-6]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.5: "The numeric integer operand shall be an integer literal or an integer numeric data item of
      *> usage display or national." A numeric, integer or index FUNCTION-IDENTIFIER is neither: it is not a
      *> literal (8.4.3.2.1: it "references the unique data item that results from the evaluation of a function"),
      *> and 15.2 4), 5) and 6) state no usage for the item such a function returns, so it is not "of usage display
      *> or national" (docs/CONFORMANCE.md D-FNUSE; kb/Work PB3691, owner 2026-10-25: "Refuse it per the spec").
      *> The pair has no defined comparison (COBOL2532, as for a USAGE COMP item). Before kb/Work PB3691 it
      *> compiled clean and compared the function's literal-form text: N = 7 against "0007" answered not equal,
      *> where the same relation on the USAGE DISPLAY item N answers equal.
      *> Shape: an INTEGER function (15.2 5)) as the LEFT operand against an alphanumeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3691R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 X PIC X(4) VALUE "0007".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION INTEGER(N) = "0007" DISPLAY "EQ" ELSE DISPLAY "NE" END-IF
           STOP RUN.
