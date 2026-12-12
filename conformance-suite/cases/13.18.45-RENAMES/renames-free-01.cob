*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2466_renames_half_national_byte
*> rules: [GR-13.18.45.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2466 (and PB1902) - ISO 13.18.45.4 GR2: "When the THROUGH phrase is specified,
      *>   data-name-1 defines an alphanumeric group item that includes all elementary items starting
      *>   with data-name-2 ..." - the alias is a storage window, addressed as an alphanumeric group
      *>   whatever the classes of the leaves under it.
      *>   cite.py: OK  13.18.45.4 2)  (General rules)
      *>   13.18.45.3 SR10 asks only that the area be "an integral number of bytes":
      *>   cite.py: OK  13.18.45.3 10)  (Syntax rules)
      *> A national character position is two bytes (D-N1), so an alphanumeric REDEFINES view can
      *> leave a window byte that only HALF a national character covers:
      *>   RA RENAMES X1 THRU T: X1 is bytes 2-3 of REC, byte 4 is the second byte of N's second
      *>     character (GX is 3 bytes, G is 4), T is bytes 5-6 - an INTERIOR half character (PB2466).
      *>   RB RENAMES N1 THRU Y2: bytes 1-3 of REC2 - the window ENDS on the first byte of N2 (PB1902).
      *>   RC RENAMES Z1 THRU T3: bytes 2-8 of REC3 - byte 4 is the second byte of NT(2), a table
      *>     cell, then NT(3) whole and T3.
      *> Values: MOVE "WXYZEF" TO REC puts W X Y Z E F in its six bytes, so RA reads XYZEF (5 bytes);
      *> MOVE "abcde" TO RA leaves REC = Wabcde. RB reads the first three of REC2's bytes, and
      *> MOVE "klm" TO RB leaves REC2 = klmSTU. RC reads the last seven of REC3's bytes, and a MOVE to
      *> it pads with spaces to its 7 bytes. Every byte is written and read through the alias exactly
      *> as the alphanumeric views see it.
      *> Before the fix each alias was refused COBOL1655 "the record's leaves do not tile the
      *> alias's storage window".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2466H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 G.
             10 N PIC N(2).
          05 GX REDEFINES G.
             10 X0 PIC X.
             10 X1 PIC X(2).
          05 T PIC X(2).
       66 RA RENAMES X1 THRU T.
       01 REC2.
          05 G2.
             10 N1 PIC N.
             10 N2 PIC N.
          05 GX2 REDEFINES G2.
             10 Y1 PIC X.
             10 Y2 PIC X(2).
             10 Y3 PIC X.
          05 T2 PIC X(2).
       66 RB RENAMES N1 THRU Y2.
       01 REC3.
          05 G3.
             10 NT PIC N OCCURS 3.
          05 GX3 REDEFINES G3.
             10 Z0 PIC X.
             10 Z1 PIC X(2).
          05 T3 PIC X(2).
       66 RC RENAMES Z1 THRU T3.
       01 W5 PIC X(5).
       PROCEDURE DIVISION.
           MOVE "WXYZEF" TO REC.
           DISPLAY FUNCTION LENGTH(RA) " " RA.
           MOVE "abcde" TO RA.
           DISPLAY REC "|" X1 "|" T.
           MOVE RA TO W5.
           DISPLAY W5.
           MOVE "PQRSTU" TO REC2.
           DISPLAY FUNCTION LENGTH(RB) " " RB.
           MOVE "klm" TO RB.
           DISPLAY REC2 "|" Y1 "|" Y2 "|" Y3.
           MOVE "ABCDEFGH" TO REC3.
           DISPLAY FUNCTION LENGTH(RC) " " RC.
           MOVE "1234567" TO RC.
           DISPLAY REC3 "|" Z1 "|" T3.
           MOVE "xyz" TO RC.
           DISPLAY REC3.
           GOBACK.
END PROGRAM PB2466H.
*>--- test
*> id: pb907-through-alias-vlg-incompatible
*> rules: [GR-13.18.45.4-2, GR-14.9.25.4-9]
*> portable: unverified
*>---
      *> kb/Work PB907 - THE ALIAS SENDER GETS 8.5.1.12's COMPATIBILITY ANSWER, NOT A FALSE KIND CLAIM.
      *> 13.18.45.4 GR2 makes SALIAS "an alphanumeric group item", so 14.9.25.3 SR9 asks whether it and
      *> the variable-length group DST are compatible. They are not: D1 is a dynamic-capacity table at
      *> relative byte position 0 and SALIAS has no table there (8.5.1.12.1 rule 1, "For each
      *> dynamic-capacity table in either group there is a corresponding table in the other group", with
      *> 8.5.1.12.2's positional correspondence). The expected diagnostic is that reason - the one the
      *> structural twin (a plain group with SALIAS's layout) draws - and never "the sending operand is
      *> not a group item", which is what this program used to be told.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB907VLN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 S1 PIC X(3) VALUE "ABC".
          05 S2 PIC X(3) VALUE "DEF".
       66 SALIAS RENAMES S1 THROUGH S2.
       01 DST.
          05 D1 PIC X(1) OCCURS DYNAMIC CAPACITY IN CAPN.
       PROCEDURE DIVISION.
       MAIN.
           MOVE SALIAS TO DST
           STOP RUN.
*>--- test
*> id: pb907_through_alias_vlg_move
*> rules: [GR-13.18.45.4-2, GR-14.9.25.4-9]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB907 - A LEVEL-66 THROUGH ALIAS IS A GROUP ITEM ON EITHER SIDE OF A VARIABLE-LENGTH MOVE.
      *>
      *> 13.18.45.4 GR2: "When the THROUGH phrase is specified, data-name-1 defines an alphanumeric group
      *> item that includes all elementary items starting with data-name-2 ... and concluding with
      *> data-name-3". 14.9.25.4 GR9: "If both the sending operand and the receiving data item are group
      *> items and one or both is a variable-length group, the following rules apply". 14.9.25.3 SR9 makes
      *> the pair legal when the groups are compatible as specified in 8.5.1.12. SALIAS (S1 THRU S3) and
      *> DST are compatible: 8.5.1.12.2 "Two tables correspond if at least one of them is a dynamic-capacity
      *> table and they occupy the same relative byte positions within their groups" - ST and D1 both start
      *> at relative byte position 2 - and 8.5.1.12.3 "Two corresponding tables match when the byte length
      *> of their elements is equal" (1 and 1). This program used to be refused with "the sending operand
      *> is not a group item", which is false of an alias by GR2.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   L1 - GR9 a) (equal lengths: 8.5.1.12.3 makes D1 the same length as ST, so both are 7 bytes):
      *>        D0 takes "CD", D3 takes "EF", and 14.6.9.2 "recreates or overwrites the receiving table
      *>        with a copy of the sending table", so D1's capacity becomes 3 and its elements are TTT.
      *>   L2 - the reverse move into the alias: the receiving table ST is fixed-capacity, and 14.6.9.2
      *>        rule 2 "If the sending table has a lower current capacity than the receiving table, all
      *>        the remaining elements of the receiving table are space filled" - B1 holds 2 elements, so
      *>        ST becomes "ZW ". S1 takes "XY", S3 takes "UV", and S0 (outside the alias) keeps "AB".
      *>   L3 - the move's result is the same through the structural twin TG (a plain group with the
      *>        alias's layout) - the equivalence GR2 states.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB907VLA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC 9.
       01 SRC.
          05 S0 PIC X(2) VALUE "AB".
          05 S1 PIC X(2) VALUE "CD".
          05 ST PIC X OCCURS 3 VALUE "T".
          05 S3 PIC X(2) VALUE "EF".
       66 SALIAS RENAMES S1 THROUGH S3.
       01 TWIN.
          05 T0 PIC X(2) VALUE "AB".
          05 TG.
             10 T1 PIC X(2) VALUE "CD".
             10 TT PIC X OCCURS 3 VALUE "T".
             10 T3 PIC X(2) VALUE "EF".
       01 DST.
          05 D0 PIC X(2).
          05 D1 PIC X OCCURS DYNAMIC CAPACITY IN DCAP.
          05 D3 PIC X(2).
       01 BACK.
          05 B0 PIC X(2).
          05 B1 PIC X OCCURS DYNAMIC CAPACITY IN BCAP.
          05 B3 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE SALIAS TO DST
           MOVE DCAP TO WS-C
           DISPLAY "L1=" WS-C " [" D0 "][" D1(1) D1(2) D1(3) "][" D3 "]"
           MOVE "XY" TO B0
           MOVE "Z" TO B1(1)
           MOVE "W" TO B1(2)
           MOVE "UV" TO B3
           MOVE BACK TO SALIAS
           DISPLAY "L2=[" SRC "]"
           MOVE TG TO DST
           MOVE DCAP TO WS-C
           DISPLAY "L3=" WS-C " [" D0 "][" D1(1) D1(2) D1(3) "][" D3 "]"
           MOVE BACK TO TG
           DISPLAY "L3=[" TWIN "]"
           GOBACK.
END PROGRAM PB907VLA.
*>--- test
*> id: pb1284-renames-bit-area-fractional
*> rules: [SR-13.18.45.3-10]
*> portable: unverified
*>---
      *> kb/Work PB1284 — ISO/IEC 1989:2023 §2023:13.18.45.3 SR10: "The area described by data-name-2 THROUGH data-name-3
      *> shall define an integral number of bytes." A (3 bits) and B (2 bits) are same-level USAGE BIT items, which
      *> §2023:8.5.1.6.3 packs into one byte, so A THRU B is a 5-bit area. Before the fix it compiled and X2 displayed
      *> 10111.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1284RB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC 1(3) USAGE BIT VALUE B"101".
          05 B PIC 1(2) USAGE BIT VALUE B"11".
          05 C PIC 1(3) USAGE BIT VALUE B"000".
       66 X2 RENAMES A THRU B.
       PROCEDURE DIVISION.
           DISPLAY "[" X2 "]".
           STOP RUN.
*>--- test
*> id: pb1284_renames_bit_whole_bytes
*> rules: [SR-13.18.45.3-10]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1284 — ISO/IEC 1989:2023 §2023:13.18.45.3 SR10: "The area described by data-name-2 THROUGH data-name-3
      *> shall define an integral number of bytes." §2023:8.5.1.6.3 packs same-level USAGE BIT items into shared bytes,
      *> so A (3 bits) + B (5 bits) is ONE byte and C + D (4 + 4 bits) is the next: X1 = A THRU B and X2 = A THRU D
      *> are whole bytes (8 and 16 bits), so both entries are legal and the program compiles and runs. (A THRU C,
      *> 11 bits, is not — the negative pb1284-renames-bit-area-fractional.) This golden pins the ACCEPTANCE side of
      *> SR10 only: the aliases are not referenced, because the alias window over packed bit items is still
      *> measured in character positions (one per bit leaf), which is a separate recorded defect.
      *> Hand-derived stdout:
      *>   101 11001 0110 1111
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1284BW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC 1(3) USAGE BIT VALUE B"101".
          05 B PIC 1(5) USAGE BIT VALUE B"11001".
          05 C PIC 1(4) USAGE BIT VALUE B"0110".
          05 D PIC 1(4) USAGE BIT VALUE B"1111".
       66 X1 RENAMES A THRU B.
       66 X2 RENAMES A THRU D.
       PROCEDURE DIVISION.
           DISPLAY A " " B " " C " " D.
           GOBACK.
END PROGRAM PB1284BW.
*>--- test
*> id: pb1283-renames-thru-precedes
*> rules: [SR-13.18.45.3-11]
*> portable: unverified
*>---
      *> kb/Work PB1283 - SR11 - data-name-3 (G) begins before data-name-2 (B).
      *>   cite.py --check 13.18.45.3 "The beginning of the storage area described by data-name-3 shall not precede the beginning of the storage area described by data-name-2" -> OK
      *> COBOL2740 (renames-entry-rule). The positive twin is conformance/85/pb1283_renames_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G.
             10 A PIC X(2) VALUE "AB".
             10 B PIC X(2) VALUE "CD".
          05 C PIC X(2) VALUE "EF".
       66 X1 RENAMES B THRU G.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1283-renames-thru-redefinition
*> rules: [SR-13.18.45.3-11]
*> portable: unverified
*>---
      *> kb/Work PB1283 - SR11 - data-name-3 (B) is a SHORTER redefinition of data-name-2 (A): its end does not follow A's end.
      *>   cite.py --check 13.18.45.3 "The beginning of the storage area described by data-name-3 shall not precede the beginning of the storage area described by data-name-2" -> OK
      *> COBOL2740 (renames-entry-rule). The positive twin is conformance/85/pb1283_renames_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(4) VALUE "abcd".
          05 B REDEFINES A PIC X(2).
          05 C PIC X(2) VALUE "ef".
       66 X1 RENAMES A THRU B.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1283-renames-thru-subordinate
*> rules: [SR-13.18.45.3-11]
*> portable: unverified
*>---
      *> kb/Work PB1283 - SR11 - data-name-3 (A) is subordinate to data-name-2 (G): its end does not follow G's end.
      *>   cite.py --check 13.18.45.3 "The beginning of the storage area described by data-name-3 shall not precede the beginning of the storage area described by data-name-2" -> OK
      *> COBOL2740 (renames-entry-rule). The positive twin is conformance/85/pb1283_renames_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G.
             10 A PIC X(2) VALUE "AB".
             10 B PIC X(2) VALUE "CD".
          05 C PIC X(2) VALUE "EF".
       66 X1 RENAMES G THRU A.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb96_renames_span_over_redefines
*> rules: [SR-13.18.45.3-11, GR-13.18.45.4-1, GR-13.18.45.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB96 - a level-66 RENAMES THRU alias is the record's STORAGE WINDOW from data-name-2's first character to
      *> data-name-3's last (13.18.45.4 GR1/GR2): a REDEFINES view inside the range adds no characters (13.18.44 -
      *> B overlays A), a FROM / THRU that is itself a redefinition maps to the area it overlays, and a boundary that
      *> falls inside a leaf (CX: C THRU H, where H redefines only the first character of G1) is a partial part -
      *> the alias reads and writes exactly those characters. Before PB96 the span listed every leaf between FROM and
      *> THRU, views included: AC was "abcdabef" (8), not "abcdef" (6).
      *> kb/Work PB1283: the former alias AB (A THRU B, B a SHORTER redefinition of A) is not legal source -
      *> 13.18.45.3 SR11: "The end of the storage area described by data-name-3 shall follow the end of the storage
      *> area described by data-name-2" (cite.py --check 13.18.45.3 -> OK 11)); see negative/pb1283-renames-thru-redefinition.
      *> kb/Work PB2518: H stands directly after G1 - 13.18.44.3 SR10 ("without intervening entries that define new
      *> storage areas", cite.py --check 13.18.44.3 -> OK 10)) - it used to follow G2, which the screen now refuses.
      *> A redefinition adds no storage, so G2 and every offset below are where they were.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB96RN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X(4) VALUE "abcd".
          05 B REDEFINES A PIC X(2).
          05 C PIC X(2) VALUE "ef".
          05 G.
             10 G1 PIC X(2) VALUE "gh".
             10 H REDEFINES G1 PIC X.
             10 G2 PIC X(2) VALUE "ij".
       66 AC RENAMES A THRU C.
       66 BC RENAMES B THRU C.
       66 CG RENAMES C THRU G1.
       66 BG RENAMES B THRU G.
       66 CX RENAMES C THRU H.
       PROCEDURE DIVISION.
           DISPLAY "AC=[" AC "] " FUNCTION LENGTH(AC).
           DISPLAY "BC=[" BC "] " FUNCTION LENGTH(BC).
           DISPLAY "CG=[" CG "] " FUNCTION LENGTH(CG).
           DISPLAY "BG=[" BG "] " FUNCTION LENGTH(BG).
           DISPLAY "CX=[" CX "] " FUNCTION LENGTH(CX).
           MOVE "12345678" TO BG.
           DISPLAY "A=[" A "] C=[" C "] G1=[" G1 "] G2=[" G2 "]".
           MOVE "XYZ" TO CX.
           DISPLAY "C=[" C "] G1=[" G1 "] AC=[" AC "]".
           GOBACK.
END PROGRAM PB96RN.
*>--- test
*> id: pb2516-renames-after-constant
*> rules: [SR-13.18.45.3-2]
*> portable: unverified
*>---
      *> kb/Work PB2516 - a constant entry ENDS the record description before it (ISO 13.5.2, 13.11.1), so a level-66
      *> entry written after one does not follow the record it renames. ISO 13.18.45.3 SR2 (cite.py OK): "All RENAMES
      *> entries referring to data items within a given record shall immediately follow the last data description
      *> entry of the associated record description entry." Before the fix R silently attached to D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2516RENCONST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D.
           05  A PIC X VALUE "A".
           05  B PIC X VALUE "B".
       01  K CONSTANT AS 3.
       66  R RENAMES A THRU B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY D.
           STOP RUN.
*>--- test
*> id: pb1283-renames-occurs-ancestor
*> rules: [SR-13.18.45.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1283 - SR3 - data-name-2 is subject to its ancestor's OCCURS clause.
      *>   cite.py --check 13.18.45.3 "Data-name-1, data-name-2 and data-name-3 shall not be subject to any OCCURS clauses" -> OK
      *> COBOL2740 (renames-entry-rule). The positive twin is conformance/85/pb1283_renames_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T OCCURS 2.
             10 A PIC X VALUE "A".
       66 X1 RENAMES A.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1283-renames-occurs-operand
*> rules: [SR-13.18.45.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1283 - SR3 - data-name-2 carries an OCCURS clause.
      *>   cite.py --check 13.18.45.3 "Data-name-1, data-name-2 and data-name-3 shall not be subject to any OCCURS clauses" -> OK
      *> COBOL2740 (renames-entry-rule). The positive twin is conformance/85/pb1283_renames_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X OCCURS 3 VALUE "A".
       66 X1 RENAMES A.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
