*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1225-constant-without-as-at-85
*> rules: [FMT-13.10.2]
*> portable: unverified
*>---
      *> kb/Work PB1225 - the constant entry (13.10) is a COBOL-2002 introduction; spelled without its optional
      *> word AS (13.10.2 does not underline it, 5.2.3) it is the same entry, so below 2002 it takes the same
      *> edition gate (COBOL0900, construct constant-entry-2002) and never a parse error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1225NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT 8.
       PROCEDURE DIVISION.
           DISPLAY K
           STOP RUN.
*>--- test
*> id: pb1227_constant_byte_length
*> rules: [GR-13.10.4-3, GR-13.10.4-5, FMT-13.6.2, FMT-13.10.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1227 - CONSTANT AS BYTE-LENGTH OF data-name-1 (ISO 13.10, 2002).
      *> 13.10.4 GR5: "the class and category of constant-name-1 is numeric. Constant-name-1 is an integer. The
      *> value of constant-name-1 is determined as specified in the BYTE-LENGTH intrinsic function with the
      *> exception that when data-name-1 is an occurs-depending group item, the maximum size of the data item is
      *> used." The byte widths are this compiler's documented ones (FUNCTION BYTE-LENGTH, INTRINSICS_DESIGN):
      *> DISPLAY 1 byte per position, NATIONAL 2 bytes per position, a COMP-5 S9(9) item 4 bytes.
      *>   K1 = 4    W  PIC X(4)
      *>   K2 = 6    WN PIC N(3)
      *>   K3 = 4    WB PIC S9(9) COMP-5
      *>   K4 = 6    G = X(2) + N(2): 2 + 4
      *>   K5 = 13   T = TN PIC 9 + E PIC X(3) OCCURS 1 TO 4 DEPENDING ON TN: the MAXIMUM, 1 + 4 x 3 (GR5's exception)
      *>   K6 = 4    C OF R (3 2): C is PIC N(2); 13.10.3 SR3 literal subscripts never change the length
      *>   BUF is PIC X(K2), 6 positions: K2 is an integer, so it may set a PICTURE repetition (13.10.3 SR2)
      *> LOCAL-STORAGE (13.6.2: "[77-level-description-entry | constant-entry | record-description-entry |
      *> type-declaration-entry] ..."): a 77, a constant entry, a type declaration and a record of that type.
      *>   LK = 5    BYTE-LENGTH OF L77, PIC X(5)
      *>   LT = AB   LR is TYPE LTYPE, whose LT is PIC X(LK2), LK2 = LK - 3 = 2: MOVE "ABC" keeps "AB"
      *> The negative halves: negative/pb1227-constant-byte-length-any-length (SR10) and
      *> negative/pb1227-constant-length-any-length (SR10's data-name-2 half).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1227BYTELEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W  PIC X(4).
       01 WN PIC N(3).
       01 WB PIC S9(9) COMP-5.
       01 G.
          05 G1 PIC X(2).
          05 G2 PIC N(2).
       01 T.
          05 TN PIC 9.
          05 E  PIC X(3) OCCURS 1 TO 4 DEPENDING ON TN.
       01 TT.
          05 R OCCURS 3.
             10 C PIC N(2) OCCURS 2.
       01 K1 CONSTANT AS BYTE-LENGTH OF W.
       01 K2 CONSTANT AS BYTE-LENGTH OF WN.
       01 K3 CONSTANT AS BYTE-LENGTH OF WB.
       01 K4 CONSTANT AS BYTE-LENGTH OF G.
       01 K5 CONSTANT AS BYTE-LENGTH OF T.
       01 K6 CONSTANT AS BYTE-LENGTH OF C OF R (3 2).
       01 BUF PIC X(K2).
       LOCAL-STORAGE SECTION.
       77 L77 PIC X(5).
       01 LK CONSTANT AS BYTE-LENGTH OF L77.
       01 LK2 CONSTANT AS LK - 3.
       01 LTYPE TYPEDEF.
          05 LT PIC X(LK2).
       01 LR TYPE LTYPE.
       PROCEDURE DIVISION.
           MOVE "ABC" TO LT OF LR
           DISPLAY "K1=" K1 " K2=" K2 " K3=" K3 " K4=" K4 " K5=" K5 " K6=" K6
           DISPLAY "BUF=" FUNCTION LENGTH(BUF) " LK=" LK " LT=" LT OF LR
           GOBACK.
END PROGRAM PB1227BYTELEN.
*>--- test
*> id: pb2465_constant_length_completed_description
*> rules: [GR-13.10.4-5, GR-13.10.4-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2465 - a constant's LENGTH OF / BYTE-LENGTH OF measures
      *> the operand AS DESCRIBED (ISO 13.10, 2002). 13.10.4 GR5 / GR6: "The
      *> value of constant-name-1 is determined as specified in the
      *> BYTE-LENGTH intrinsic function" / "... the LENGTH intrinsic
      *> function", so every clause that decides the operand's size applies
      *> first, wherever it is written:
      *>   KP  = 3  BYTE-LENGTH OF PV: 13.18.60.4 GR1, the group's USAGE
      *>            PACKED-DECIMAL "applies ... to each elementary item in
      *>            the group" - S9(5) packed, 3 bytes
      *>   KV  = 8  BYTE-LENGTH OF V: the group's USAGE NATIONAL - 9(4)
      *>            national, 2 bytes per national character
      *>   KVL = 4  LENGTH OF V: 4 national character positions
      *>   KG  = 6  LENGTH OF G: 13.18.57.4 GR1, TYPE T "as though the data
      *>            description identified by type-name-1 had been coded in
      *>            place" - X(5) + Y X(1); T is declared AFTER B demands KG
      *>   KI  = 5  LENGTH OF VI: 13.16.3 SR9, VALUE "ABCD" implies PIC X(4)
      *>   KS  = 4  LENGTH OF S: 13.18.52.4 GR1, the group's SIGN LEADING
      *>            SEPARATE applies to N - S9(3) plus a separate sign
      *>   KW  = 4  LENGTH OF W, inside the record R its constant is
      *>            demanded by (A PIC X(KW)): W inherits R's SIGN clause
      *>   KS3 = 3  BYTE-LENGTH OF G3: 13.18.49.4 GR3, the USAGE of SW's
      *>            alphanumeric group applies to S3 SAME AS SW
      *> Each value is displayed beside the intrinsic it is defined by, and
      *> A, B and C are described with the constants. Before the fix the
      *> operands were measured before the description-completion passes
      *> (measured: a national group's leaf 4 bytes, a record holding a
      *> TYPE'd member 1, a group SIGN SEPARATE leaf 3), in silence. The
      *> negative half: constants are 2002, refused at 85
      *> (negative/constant-at-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2465CD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE PACKED-DECIMAL.
          05 PV PIC S9(5).
       01 KP CONSTANT AS BYTE-LENGTH OF PV.
       01 H USAGE NATIONAL.
          05 V PIC 9(4).
       01 KV CONSTANT AS BYTE-LENGTH OF V.
       01 KVL CONSTANT AS LENGTH OF V.
       01 G.
          05 X TYPE T.
          05 Y PIC X.
       01 B PIC X(KG).
       01 KG CONSTANT AS LENGTH OF G.
       01 T TYPEDEF PIC X(5).
       01 VI.
          05 VW VALUE "ABCD".
          05 VY PIC X.
       01 KI CONSTANT AS LENGTH OF VI.
       01 S SIGN IS LEADING SEPARATE.
          05 N PIC S9(3).
       01 KS CONSTANT AS LENGTH OF S.
       01 R SIGN IS LEADING SEPARATE.
          05 A PIC X(KW).
          05 W PIC S9(3).
       01 KW CONSTANT AS LENGTH OF W.
       01 SRC USAGE PACKED-DECIMAL.
          05 SW PIC S9(5).
       01 G3.
          05 S3 SAME AS SW.
       01 KS3 CONSTANT AS BYTE-LENGTH OF G3.
       01 C PIC X(KS3).
       PROCEDURE DIVISION.
           DISPLAY "KP=" KP " " FUNCTION BYTE-LENGTH(PV)
           DISPLAY "KV=" KV " " FUNCTION BYTE-LENGTH(V)
               " KVL=" KVL " " FUNCTION LENGTH(V)
           DISPLAY "KG=" KG " " FUNCTION LENGTH(G)
               " B=" FUNCTION LENGTH(B)
           DISPLAY "KI=" KI " " FUNCTION LENGTH(VI)
           DISPLAY "KS=" KS " " FUNCTION LENGTH(S)
           DISPLAY "KW=" KW " " FUNCTION LENGTH(W)
               " A=" FUNCTION LENGTH(A)
           DISPLAY "KS3=" KS3 " " FUNCTION BYTE-LENGTH(G3)
               " C=" FUNCTION LENGTH(C)
           GOBACK.
END PROGRAM PB2465CD.
*>--- test
*> id: constant_entry
*> rules: [SR-13.10.3-1, GR-13.10.4-1, GR-13.10.4-2, GR-13.10.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:13.10 constant entries (2002). A constant is a COMPILE-TIME
      *> substitution: §2023:13.10.4 GR1/GR3 — references are "as if [the]
      *> literal were written where constant-name-1 is written"; the
      *> entry occupies NO storage. AS forms covered: a literal (GR1/GR2
      *> — incl. the §2023:13.10.3 SR1 reclassification, so AS 0.25 keeps its
      *> non-integer value, and a §2023:8.8.3 concatenation, which folds
      *> first per §2023:8.8.3.3 GR3); an arithmetic expression (§2023:13.10.4 GR4 —
      *> §2023:7.3.6 compile-time arithmetic, result truncated to an
      *> integer), including a PRIOR constant as an operand (§2023:13.10.3
      *> SR2/SR7); and LENGTH OF (GR6 — the §2023:15.50 LENGTH value).
      *> Substitution positions exercised: an OCCURS bound + a PICTURE
      *> repetition count (§2023:13.10.3 SR2), VALUE clauses (01 and
      *> level-88), a subscript, MOVE/DISPLAY operands, arithmetic, and
      *> relation conditions. §2023:13.10.3 SR9: a duplicated constant-name
      *> with the SAME specification is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KONSTP10CT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K-MAX   CONSTANT AS 5.
       01 K-WID   CONSTANT AS 4.
       01 K-EXPR  CONSTANT AS (2 + 3) * 4 - 6 / 2.
       01 K-FRAC  CONSTANT AS 0.25.
       01 K-STR   CONSTANT AS "NIL".
       01 K-CAT   CONSTANT AS "AB" & "CD".
       01 K-TWICE CONSTANT AS K-MAX * 2.
       01 K-MAX   CONSTANT AS 5.
       01 W-REC.
          05 W-A PIC X(3).
          05 W-B PIC 9(4).
       01 K-LEN   CONSTANT AS LENGTH OF W-REC.
       01 W-TXT   PIC X(K-WID) VALUE K-STR.
       01 W-TAB.
          05 T-ENT PIC 9 OCCURS K-MAX.
       01 W-SUM   PIC 9(3).
          88 SUM-FULL VALUE K-EXPR.
       01 W-I     PIC 9.
       01 W-FRAC  PIC 9V99.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "K-MAX=" K-MAX.
           DISPLAY "EXPR=" K-EXPR.
           DISPLAY "FRAC=" K-FRAC.
           DISPLAY "STR=" K-STR.
           DISPLAY "CAT=" K-CAT.
           DISPLAY "TWICE=" K-TWICE.
           DISPLAY "LEN=" K-LEN.
           DISPLAY "TXT=" W-TXT.
           MOVE 0 TO W-SUM.
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > K-MAX
               MOVE W-I TO T-ENT(W-I)
               ADD T-ENT(W-I) TO W-SUM
           END-PERFORM.
           DISPLAY "SUM=" W-SUM.
           DISPLAY "LAST=" T-ENT(K-MAX).
           MOVE K-EXPR TO W-SUM.
           IF SUM-FULL DISPLAY "88-HIT" END-IF.
           IF W-SUM > K-MAX DISPLAY "REL-GT" END-IF.
           COMPUTE W-FRAC = K-FRAC * 8.
           DISPLAY "FCOMP=" W-FRAC.
           GOBACK.
END PROGRAM KONSTP10CT.
*>--- test
*> id: pb1230_constant_literal_as_written
*> rules: [SR-13.10.3-1, SR-13.10.3-9]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1230. ISO 13.10.4 GR1: if literal-1 is specified, "the
      *> effect of specifying constant-name-1 in other than this entry is
      *> as if literal-1 ... were written where constant-name-1 is
      *> written" - literal-1 AS WRITTEN, its sign and its decimal
      *> separator included. Under DECIMAL-POINT IS COMMA (12.3.7.4 GR14a)
      *> 1,5 is the legal spelling; before PB1230 the constant carried the
      *> evaluator's normalized text '1.5', every reference re-checked
      *> that as a literal, and COBOL0895 refused this program. AS +5
      *> displayed '5' where the literal +5 displays '+5'.
      *> 13.10.3 SR9: a duplicated constant-name is legal when its
      *> specification is the same - K2 is written twice, differing only
      *> in separator spacing and letter case, which the text-word
      *> comparison (7.2.3.4 9) c)) does not distinguish.
      *> Expected values: each constant line equals the line for the
      *> literal written in its place (GR1); KC + 1 is 2,5 truncated to 2
      *> (13.10.4 GR4, 7.3.6.3 GR3); KC * 2 = 3,0; X(KI) is X(3) and
      *> OCCURS KI is OCCURS 3 (13.10.3 SR2 - KI is an integer).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1230P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KP CONSTANT AS +5.
       01  KC CONSTANT AS 1,5.
       01  KI CONSTANT AS +3.
       01  K2 CONSTANT AS KC + 1.
       01  k2 CONSTANT AS kc   +   1.
       01  T  PIC X(KI) VALUE "ABC".
       01  TB.
           05  E PIC X OCCURS KI.
       01  N  PIC 9V9 VALUE KC.
       01  NE PIC 9,9.
       01  M  PIC 9V9.
       PROCEDURE DIVISION.
           DISPLAY KP
           DISPLAY +5
           MOVE N TO NE
           DISPLAY NE
           MOVE KC TO NE
           DISPLAY NE
           MOVE 1,5 TO NE
           DISPLAY NE
           COMPUTE M = KC * 2
           MOVE M TO NE
           DISPLAY NE
           DISPLAY K2
           DISPLAY T
           MOVE "XYZ" TO TB
           DISPLAY E (KI)
           IF KC = 1,5 DISPLAY "EQ" ELSE DISPLAY "NE" END-IF
           GOBACK.
END PROGRAM PB1230P1.
*>--- test
*> id: pb1227-constant-byte-length-any-length
*> rules: [SR-13.10.3-10]
*> portable: unverified
*>---
      *> 13.10.3 SR10: "Data-name-1 and data-name-2 shall not be described with the ANY LENGTH clause" - the
      *> data-name-1 (BYTE-LENGTH OF) half (kb/Work PB1227). The ANY LENGTH clause itself is legal in a contained
      *> program's linkage section, so the constant entry's rule is the only one broken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1227OUTER.
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1227INNER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       01 K CONSTANT AS BYTE-LENGTH OF L.
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB1227INNER.
       END PROGRAM PB1227OUTER.
*>--- test
*> id: pb1227-constant-length-any-length
*> rules: [SR-13.10.3-10]
*> portable: unverified
*>---
      *> 13.10.3 SR10: "Data-name-1 and data-name-2 shall not be described with the ANY LENGTH clause" - the
      *> data-name-2 (LENGTH OF) half (kb/Work PB1227). The ANY LENGTH clause itself is legal in a contained
      *> program's linkage section, so the constant entry's rule is the only one broken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1227LOUTER.
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1227LINNER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       01 K CONSTANT AS LENGTH OF L.
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB1227LINNER.
       END PROGRAM PB1227LOUTER.
*>--- test
*> id: pb1226-constant-length-report-group
*> rules: [SR-13.10.3-11]
*> portable: unverified
*>---
      *> kb/Work PB1226 - 13.10.3 SR11: "Data-name-1 and data-name-2, if defined in the report section, shall
      *> reference elementary report items". DL is a report group description entry with a subordinate entry,
      *> so LENGTH OF DL is refused by that rule (it used to be refused as an undefined data-name).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1226NKG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1226NKG.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES.
       01  DL TYPE DE LINE PLUS 1.
           03  EL COLUMN 1 PIC X(5) VALUE "ABCDE".
       01  KG CONSTANT AS LENGTH OF DL.
       PROCEDURE DIVISION.
           DISPLAY KG
           STOP RUN.
*>--- test
*> id: pb1226_constant_length_report_item
*> rules: [SR-13.10.3-11]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1226 - 13.10.3 SR11: "Data-name-1 and data-name-2, if defined in the report section, shall
      *> reference elementary report items" (ISO 13.10, 2002) - so a constant's LENGTH OF / BYTE-LENGTH OF may
      *> measure an ELEMENTARY report item, as the LENGTH / BYTE-LENGTH functions do (13.10.4 GR5/GR6):
      *>   KL = 5   LENGTH OF EL IN RP, EL is PIC X(5) (qualified by its report-name, 8.4.2.2.3 SR4)
      *>   KW = 5   the same item measured from WORKING-STORAGE, which precedes the REPORT SECTION
      *>   KN = 6   BYTE-LENGTH OF EN OF DL, EN is PIC N(3): 2 bytes per national position (the 15.14 value)
      *>   KF = 5   LENGTH OF EF, written BEFORE the report group that describes EF, whose PICTURE is X(KL) -
      *>            KL itself written after EF (13.10.3 SR2 repetition; SR4 forbids only a circular dependence)
      *> The negative half: negative/pb1226-constant-length-report-group (a report group is not elementary).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1226KLR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1226KLR.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  KW CONSTANT AS LENGTH OF EL.
       01  KN CONSTANT AS BYTE-LENGTH OF EN OF DL.
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES.
       01  KF CONSTANT AS LENGTH OF EF.
       01  DL TYPE DE LINE PLUS 1.
           03  EL COLUMN 1 PIC X(5) VALUE "ABCDE".
           03  EN COLUMN 7 PIC N(3) VALUE N"XYZ".
           03  EF COLUMN 11 PIC X(KL) VALUE "QQQQQ".
       01  KL CONSTANT AS LENGTH OF EL IN RP.
       PROCEDURE DIVISION.
           DISPLAY "KL=" KL " KW=" KW " KN=" KN " KF=" KF
           GOBACK.
END PROGRAM PB1226KLR.
*>--- test
*> id: pb1213-constant-length-variable-group
*> rules: [SR-13.10.3-12]
*> portable: unverified
*>---
      *> kb/Work PB1213 — ISO/IEC 1989:2023 §2023:13.10.3 SR12: "Data-name-1 and data-name-2 shall not be dynamic-length
      *> elementary items or variable-length groups." G is a variable-length group (§2023:8.5.1.12.1) because the
      *> dynamic-length elementary item W is subordinate to it. Before the fix the screen walked dynamic-capacity
      *> TABLES only, so this compiled and DISPLAY K printed 2 — the length of G's fixed part.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1213CL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(2).
          05 W PIC X DYNAMIC LENGTH.
       01 K CONSTANT AS LENGTH OF G.
       PROCEDURE DIVISION.
           DISPLAY K.
           STOP RUN.
*>--- test
*> id: pb1213_varlen_neighbours
*> rules: [SR-13.10.3-12, GR-13.10.4-6, SR-13.18.5.3-2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1213 — ONE screen for "a dynamic-length elementary item or a variable-length group", and ONE
      *> LENGTH fold for the CONSTANT entry and the LENGTH function.
      *> ISO/IEC 1989:2023 §2023:8.5.1.12.1: "A variable-length group is a group item whose data description has at
      *> least one dynamic-length elementary item or dynamic-capacity table as a subordinate item." §2023:13.10.3 SR12
      *> ("Data-name-1 and data-name-2 shall not be dynamic-length elementary items or variable-length groups")
      *> and §2023:13.18.5.3 SR2 (a BASED subject) bar exactly that pair — and NOTHING ELSE. §2023:13.10.4 GR6: the value
      *> "is determined as specified in the LENGTH intrinsic function with the exception that when data-name-2 is
      *> an occurs-depending group item, the maximum size of the data item is used". This golden pins:
      *>   K1 = LENGTH OF T (1): T is itself a dynamic-capacity table, not a variable-length group (nothing
      *>        variable is SUBORDINATE to it); one element is E1 X(3) + E2 9(2) = 5 character positions.
      *>        (Before the fix the private table walk refused this with an SR12 message.)
      *>   K2 = LENGTH OF E1 (1): an elementary item inside the dynamic table, fixed = 3.
      *>   K3 = LENGTH OF H: an occurs-depending group is NOT a variable-length group; GR6's exception gives
      *>        the maximum size = 4 + 2 * 5 = 14.
      *>   K4 = LENGTH OF GN: §2023:15.50.4 RV3 — an alphanumeric group counts alphanumeric character positions:
      *>        X(2) + N(2) at two positions per national character = 6 (the CONSTANT used to answer 4).
      *>   K5 = LENGTH OF BT: §2023:15.50.4 RV1 — an elementary boolean item counts BOOLEAN positions = 8 (not the one
      *>        byte a USAGE BIT PIC 1(8) occupies).
      *>   Each K is DISPLAYed beside FUNCTION LENGTH of the same item, which must agree (GR6).
      *>   BF, a BASED fixed-length group, allocates and holds its values (SR2 does not bite).
      *> Hand-derived stdout:
      *>   K=5 3 14 6 8
      *>   F=6 8
      *>   BF=ABC12
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1213VN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(2).
          05 T OCCURS DYNAMIC.
             10 E1 PIC X(3).
             10 E2 PIC 9(2).
       01 H.
          05 H1 PIC 9(4) VALUE 2.
          05 H2 PIC X(2) OCCURS 1 TO 5 DEPENDING ON H1.
       01 GN.
          05 GN1 PIC X(2).
          05 GN2 PIC N(2).
       01 BT PIC 1(8) USAGE BIT.
       01 K1 CONSTANT AS LENGTH OF T (1).
       01 K2 CONSTANT AS LENGTH OF E1 (1).
       01 K3 CONSTANT AS LENGTH OF H.
       01 K4 CONSTANT AS LENGTH OF GN.
       01 K5 CONSTANT AS LENGTH OF BT.
       01 BF BASED.
          05 BF1 PIC X(3).
          05 BF2 PIC 9(2).
       PROCEDURE DIVISION.
           DISPLAY "K=" K1 " " K2 " " K3 " " K4 " " K5.
           DISPLAY "F=" FUNCTION LENGTH(GN) " " FUNCTION LENGTH(BT).
           ALLOCATE BF.
           MOVE "ABC" TO BF1.
           MOVE 12 TO BF2.
           DISPLAY "BF=" BF.
           GOBACK.
END PROGRAM PB1213VN.
*>--- test
*> id: pb1947-report-column-constant-zero
*> rules: [SR-13.10.3-2]
*> portable: unverified
*>---
*> kb/Work PB1947 - ISO 5.5 1): an integer-n "shall be unsigned and nonzero unless otherwise specified in
*>   the associated rules", and 13.10.4 GR1 makes COLUMN KZ "as if" COLUMN 0 were written.
*>   cite.py: OK  5.5 1)  (Integer operands)
*>   cite.py: OK  13.10.4 1)  (General rules)
*> No rule of the COLUMN clause permits zero (13.18.14.3), so a zero constant is COBOL2386 exactly as the
*> literal is. (A LINE PLUS operand, by contrast, "may be zero": 13.18.35.3 SR3.)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1947N2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB1947N2.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  KZ CONSTANT AS 0.
REPORT SECTION.
RD  R PAGE LIMIT IS 20 LINES.
01  D1 TYPE DE LINE PLUS 1.
    03  COLUMN KZ PIC X(2) VALUE "AB".
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
