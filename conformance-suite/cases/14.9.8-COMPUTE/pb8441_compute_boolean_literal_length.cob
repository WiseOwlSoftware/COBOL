*>--- conformance-case
*> id: pb8441_compute_boolean_literal_length
*> rules: [GR-14.9.8.4-3, 2014-GR-14.9.7.3-3, 2002-GR-14.8.7.3-3]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> The value COMPUTE stores has the length a boolean expression has
*> everywhere (§2023:8.8.2 GR9 and GR10, §2014:8.8.2 GR7 and GR8,
*> §2002:8.8.2 GR7 and GR8): the shorter operand is extended with
*> boolean zeros, and the length is that of "the larger item
*> referenced in that operation", a literal included. §2023:14.9.8.4
*> GR3 (§2014:14.9.7.3 GR3, §2002:14.8.7.3 GR3) says it again of the
*> whole expression: "the largest boolean item referenced in the
*> expression".
*> DERIVATION. Z1 is 0, P2 is 01, P5 is 10100.
*> 1 P2 B-OR B"10100": 01000 or 10100 = 11100.
*> 2 B-NOT of it: 00011.
*> 3 P2 B-OR P5: 11100.
*> 4 B"01" B-OR B"10100": 11100.
*> 5 Z1 B-OR B"111": 111.
*> 6 Z1 B-OR (B"001" B-OR B"110"): 111.
*> 7 an ALL literal has the length of the other operand
*>   (§2023:8.3.3.6.4 GR2): Z1 B-OR ALL B"1" is 1, and P2 B-OR
*>   ALL B"10" is 11.
*> 8 one value of five positions, 11100, stored in three receivers:
*>   R8, eight positions, zeros to the right; RJ, the same length and
*>   JUSTIFIED, zeros to the left; R2, two positions, cut to the
*>   right.
*> 9 the relation has the same length: 11100 is equal to B"111", which
*>   is extended with zeros, and not to B"11".
*> The determination is D-COMPUTE-BOOLEAN-LENGTH of the conformance
*> statement of WiseOwl COBOL (kb/Work PB8441, PB9157).
PROGRAM-ID. P8441B.
DATA DIVISION. WORKING-STORAGE SECTION.
01 Z1 PIC 1 VALUE B"0".
01 P2 PIC 1(2) VALUE B"01".
01 P5 PIC 1(5) VALUE B"10100".
01 R8 PIC 1(8).
01 RJ PIC 1(8) JUSTIFIED RIGHT.
01 R2 PIC 1(2).
PROCEDURE DIVISION.
    COMPUTE R8 = P2 B-OR B"10100". DISPLAY "1 " R8.
    COMPUTE R8 = B-NOT (P2 B-OR B"10100"). DISPLAY "2 " R8.
    COMPUTE R8 = P2 B-OR P5. DISPLAY "3 " R8.
    COMPUTE R8 = B"01" B-OR B"10100". DISPLAY "4 " R8.
    COMPUTE R8 = Z1 B-OR B"111". DISPLAY "5 " R8.
    COMPUTE R8 = Z1 B-OR (B"001" B-OR B"110"). DISPLAY "6 " R8.
    COMPUTE R8 = Z1 B-OR ALL B"1". DISPLAY "7 " R8.
    COMPUTE R8 = P2 B-OR ALL B"10". DISPLAY "7 " R8.
    COMPUTE R8 RJ R2 = P2 B-OR B"10100".
    DISPLAY "8 " R8 " " RJ " " R2.
    IF (P2 B-OR B"10100") = B"111" DISPLAY "9 EQUAL"
    ELSE DISPLAY "9 NOT EQUAL" END-IF.
    IF (P2 B-OR B"10100") = B"11" DISPLAY "9 EQUAL"
    ELSE DISPLAY "9 NOT EQUAL" END-IF.
    STOP RUN.
END PROGRAM P8441B.
