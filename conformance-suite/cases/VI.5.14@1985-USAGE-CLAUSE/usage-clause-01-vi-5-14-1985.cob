      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_5_14_2
      *> rules: [1985-FMT-VI.5.14.2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.14.2 (THE USAGE CLAUSE). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USAGET.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  B-ITEM PIC S9(4) USAGE IS BINARY.
       77  C-ITEM PIC S9(4) USAGE COMPUTATIONAL.
       77  K-ITEM PIC S9(4) COMP.
       77  D-ITEM PIC 9(4) USAGE DISPLAY.
       77  X-ITEM USAGE IS INDEX.
       77  P-ITEM PIC S9(4) PACKED-DECIMAL.
       77  R-ITEM PIC 9(4).
       01  R-ITEM-E PIC ZZZ9.
       01  D-ITEM-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE 12 TO B-ITEM.
           MOVE 30 TO C-ITEM.
           ADD B-ITEM C-ITEM GIVING K-ITEM.
           MOVE 100 TO P-ITEM.
           ADD K-ITEM TO P-ITEM.
           MOVE P-ITEM TO R-ITEM.
           MOVE R-ITEM TO R-ITEM-E
           DISPLAY R-ITEM-E.
           MOVE 7 TO D-ITEM.
           MOVE D-ITEM TO D-ITEM-E
           DISPLAY D-ITEM-E.
           EXIT PROGRAM.
       END PROGRAM USAGET.
      *>--- test
      *> id: g85_bf12_03
      *> rules: [1985-GR-VI.5.14.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.14.4 GR2 - the USAGE clause "specifies the manner in
      *> which a data item is represented in the storage of a computer.
      *> It does not affect the use of the data item".
      *> Five items share one PICTURE, S9(4), and one value, -1234, and
      *> differ ONLY in usage: implicit DISPLAY (GR6), USAGE IS DISPLAY,
      *> BINARY, COMPUTATIONAL and PACKED-DECIMAL. GR2 says the same
      *> statements give the same results whatever the representation.
      *> DERIVED:
      *>  ADD: ADD 1 to each gives -1233; moved to a -9999 numeric
      *>   edited item each prints "-1233".
      *>  ANUM: each moved to a PIC X(4) item. §1985:VI.6.19.4 GR4a: the
      *>   operational sign is not moved and "conversion of the sending
      *>   operand to the internal representation of the receiving
      *>   operand takes place", so every usage gives "1233".
      *>  CMP: each compares equal to -1233 and to the DISPLAY item.
      *>  MUL: MULTIPLY 2 BY each, DIVIDE 4 INTO each:
      *>   -1233 * 2 = -2466,
      *>   / 4 = -616.5 truncated to -616 (no ROUNDED: §1985:VI.6.4.1
      *>   "truncation is relative to the size provided for the
      *>   resultant identifier"); prints "-0616".
      *> A usage whose representation leaked into its use (a sign lost
      *> or a digit mangled in conversion) breaks a column.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1203.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ND   PIC S9(4) VALUE -1234.
       01  NX   PIC S9(4) USAGE IS DISPLAY VALUE -1234.
       01  NB   PIC S9(4) USAGE IS BINARY VALUE -1234.
       01  NC   PIC S9(4) USAGE IS COMPUTATIONAL VALUE -1234.
       01  NP   PIC S9(4) USAGE IS PACKED-DECIMAL VALUE -1234.
       01  E1   PIC -9999.
       01  E2   PIC -9999.
       01  E3   PIC -9999.
       01  E4   PIC -9999.
       01  E5   PIC -9999.
       01  A1   PIC X(4).
       01  A2   PIC X(4).
       01  A3   PIC X(4).
       01  A4   PIC X(4).
       01  A5   PIC X(4).
       01  FLG  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO ND NX NB NC NP.
           MOVE ND TO E1.
           MOVE NX TO E2.
           MOVE NB TO E3.
           MOVE NC TO E4.
           MOVE NP TO E5.
           DISPLAY "ADD=" E1 " " E2 " " E3 " " E4 " " E5.
           MOVE ND TO A1.
           MOVE NX TO A2.
           MOVE NB TO A3.
           MOVE NC TO A4.
           MOVE NP TO A5.
           DISPLAY "ANUM=" A1 " " A2 " " A3 " " A4 " " A5.
           MOVE "NO" TO FLG.
           IF ND = -1233 AND NX = -1233 AND NB = -1233
              AND NC = -1233 AND NP = -1233
              AND NB = ND AND NC = ND AND NP = ND
               MOVE "YES" TO FLG
           END-IF.
           DISPLAY "CMP=" FLG.
           MULTIPLY 2 BY ND NX NB NC NP.
           DIVIDE 4 INTO ND NX NB NC NP.
           MOVE ND TO E1.
           MOVE NX TO E2.
           MOVE NB TO E3.
           MOVE NC TO E4.
           MOVE NP TO E5.
           DISPLAY "MUL=" E1 " " E2 " " E3 " " E4 " " E5.
           EXIT PROGRAM.
       END PROGRAM G85BF1203.
      *>--- test
      *> id: g85_bf12_05
      *> rules: [1985-GR-VI.5.14.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). the expected output reads
      *> an item whose representation the implementor specifies: "Each
      *> implementor specifies the precise effect of the USAGE IS
      *> COMPUTATIONAL clause upon the alignment and representation"
      *> (§1985:VI.5.14.4 GR4; BINARY GR3 and PACKED-DECIMAL GR9 say
      *> the same), and the bytes it shows are read through another
      *> description of the same storage, or copied with no conversion.
      *> the expected output reads a signed item whose SIGN clause is
      *> absent or not SEPARATE: "the implementor will define the
      *> position and representation of the operational sign"
      *> (§1985:VI.5.12.4 GR4), so what a DISPLAY, a REDEFINES view or
      *> a byte copy shows of it is the implementor's. No portable
      *> program observes the expected lines, so the test stays out of
      *> the portable suite and WiseOwl alone runs it.
      *> §1985:VI.5.14.4 GR3 - USAGE IS BINARY: radix 2; the implementor
      *> specifies alignment and representation, sign included; and
      *> "Sufficient computer storage must be allocated by the
      *> implementor to contain the maximum range of values implied by
      *> the associated decimal PICTURE character-string."
      *> DERIVED FROM THE 1985 TEXT:
      *>  RANGE: each item holds its PICTURE's extreme values both
      *>   ways: S9(4) 9999/-9999, S9(9) 999999999, S9(18)
      *>   999999999999999999 and its negative. Each compares equal to
      *>   the literal moved in; any narrower storage fails a leg.
      *>  EDIT: the S9(18) extreme moved to -9(18) prints all 18 nines.
      *>  CEIL: §1985:VI.6.4.2 GR3 - for BINARY "the largest value that
      *>   can be contained in the resultant identifier is the maximum
      *>   value implied by the associated decimal PICTURE
      *>   character-string", so ADD 1 to S9(4) BINARY 9999 is a size
      *>   error (YES) and the item keeps 9999 (KEEP=YES).
      *> DERIVED FROM THE IMPLEMENTOR'S STATEMENT GR3 CALLS FOR
      *> (docs/conformance/7/DOC-A.1-205): two's complement, most
      *> significant byte first, 2 bytes for 3-4 digits, no alignment.
      *>  WIDTH: group X + S9(4) BINARY + X is 4 positions; moved to a
      *>   PIC X(6) item (§1985:VI.6.19.4 GR5, an alphanumeric move with
      *>   space fill) "z" lands in position 4 and 5-6 are spaces.
      *>  BE: -1234 is X"FB2E"; FUNCTION ORD (§1989:A.2.31.1, "The
      *>   lowest ordinal position is 1"; written in COMPUTE because an
      *>   integer function "may be used only in an arithmetic
      *>   expression", §1985:IV.4.3.8.3.3 SR4) of bytes 2 and 3 of that
      *>   image is 251+1 = 252 and 46+1 = 47 in the native collating
      *>   sequence (byte value order).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1205.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B4   PIC S9(4)  USAGE IS BINARY.
       01  B9   PIC S9(9)  USAGE IS BINARY.
       01  B18  PIC S9(18) USAGE IS BINARY.
       01  E18  PIC -9(18).
       01  GB.
           05  GB-A  PIC X VALUE "a".
           05  GB-N  PIC S9(4) USAGE IS BINARY VALUE -1234.
           05  GB-Z  PIC X VALUE "z".
       01  XB   PIC X(6).
       01  O1   PIC 999.
       01  O2   PIC 999.
       01  FLG  PIC X(3).
       01  FL2  PIC X(3).
       01  O1-E PIC ZZ9.
       01  O2-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "NO" TO FLG.
           MOVE 9999 TO B4.
           IF B4 = 9999
               MOVE -9999 TO B4
               IF B4 = -9999
                   MOVE "YES" TO FLG
               END-IF
           END-IF.
           DISPLAY "R4=" FLG.
           MOVE "NO" TO FLG.
           MOVE 999999999 TO B9.
           IF B9 = 999999999
               MOVE -999999999 TO B9
               IF B9 = -999999999
                   MOVE "YES" TO FLG
               END-IF
           END-IF.
           DISPLAY "R9=" FLG.
           MOVE "NO" TO FLG.
           MOVE 999999999999999999 TO B18.
           IF B18 = 999999999999999999
               MOVE "YES" TO FLG
           END-IF.
           DISPLAY "R18=" FLG.
           MOVE -999999999999999999 TO B18.
           MOVE B18 TO E18.
           DISPLAY "EDIT=" E18.
           MOVE 9999 TO B4.
           MOVE "NO" TO FLG.
           ADD 1 TO B4
               ON SIZE ERROR MOVE "YES" TO FLG
           END-ADD.
           MOVE "NO" TO FL2.
           IF B4 = 9999
               MOVE "YES" TO FL2
           END-IF.
           DISPLAY "CEIL=" FLG " KEEP=" FL2.
           MOVE GB TO XB.
           MOVE "NO" TO FLG.
           IF XB(1:1) = "a" AND XB(4:1) = "z" AND XB(5:2) = SPACES
               MOVE "YES" TO FLG
           END-IF.
           DISPLAY "WIDTH=" FLG.
           COMPUTE O1 = FUNCTION ORD(XB(2:1)).
           COMPUTE O2 = FUNCTION ORD(XB(3:1)).
           MOVE O1 TO O1-E
           MOVE O2 TO O2-E
           DISPLAY "BE=" O1-E " " O2-E.
           EXIT PROGRAM.
       END PROGRAM G85BF1205.
      *>--- test
      *> id: g85_bf12_06
      *> rules: [1985-GR-VI.5.14.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). the expected output reads
      *> an item whose representation the implementor specifies: "Each
      *> implementor specifies the precise effect of the USAGE IS
      *> COMPUTATIONAL clause upon the alignment and representation"
      *> (§1985:VI.5.14.4 GR4; BINARY GR3 and PACKED-DECIMAL GR9 say
      *> the same), and the bytes it shows are read through another
      *> description of the same storage, or copied with no conversion.
      *> the expected output reads a signed item whose SIGN clause is
      *> absent or not SEPARATE: "the implementor will define the
      *> position and representation of the operational sign"
      *> (§1985:VI.5.12.4 GR4), so what a DISPLAY, a REDEFINES view or
      *> a byte copy shows of it is the implementor's. No portable
      *> program observes the expected lines, so the test stays out of
      *> the portable suite and WiseOwl alone runs it.
      *> §1985:VI.5.14.4 GR4 - USAGE IS COMPUTATIONAL: "a radix and
      *> format specified by the implementor", whose effect on
      *> alignment,
      *> representation (sign included) "and upon the range of values
      *> that the data item can hold" the implementor specifies.
      *> The rule's observable is the implementor's statement, and this
      *> case holds the implementation to it: docs/conformance/7/
      *> DOC-A.1-208 makes COMPUTATIONAL (and COMP, §1985:VI.5.14.3 SR4
      *> "COMP is an abbreviation for COMPUTATIONAL") identical to
      *> BINARY
      *> (DOC-A.1-205: two's complement, most significant byte first,
      *> 2 bytes for 3-4 digits, no alignment) with the PICTURE's digit
      *> count as its range.
      *> DERIVED:
      *>  WIDTH: group X + S9(4) COMPUTATIONAL + X is 4 positions; moved
      *>   to PIC X(6) (§1985:VI.6.19.4 GR5) "z" is position 4 and 5-6
      *>   are spaces.
      *>  BE: -1234 is X"FB2E"; FUNCTION ORD of bytes 2 and 3 is
      *>   251+1 = 252 and 46+1 = 47 (§1989:A.2.31.1 "The lowest ordinal
      *>   position is 1"; used in COMPUTE, §1985:IV.4.3.8.3.3 SR4).
      *>  IDENT: the same picture and value as COMPUTATIONAL, COMP and
      *>   BINARY give the same image, neighbours included.
      *>  HOLD: 9999 and -9999 are held (the PICTURE's range).
      *>  SIZE / KEEP: the largest value the item "can hold" is 9999, so
      *>   ADD 1 is a size error (§1985:VI.6.4.2 GR3) and with ON SIZE
      *>   ERROR the item keeps 9999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1206.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GU.
           05  GU-A  PIC X VALUE "a".
           05  GU-N  PIC S9(4) USAGE IS COMPUTATIONAL VALUE -1234.
           05  GU-Z  PIC X VALUE "z".
       01  GC.
           05  GC-A  PIC X VALUE "a".
           05  GC-N  PIC S9(4) USAGE IS COMP VALUE -1234.
           05  GC-Z  PIC X VALUE "z".
       01  GB.
           05  GB-A  PIC X VALUE "a".
           05  GB-N  PIC S9(4) USAGE IS BINARY VALUE -1234.
           05  GB-Z  PIC X VALUE "z".
       01  XU   PIC X(6).
       01  XC   PIC X(6).
       01  XB   PIC X(6).
       01  RNG  PIC S9(4) COMPUTATIONAL.
       01  O1   PIC 999.
       01  O2   PIC 999.
       01  FLG  PIC X(3).
       01  FL2  PIC X(3).
       01  O1-E PIC ZZ9.
       01  O2-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE GU TO XU.
           MOVE GC TO XC.
           MOVE GB TO XB.
           MOVE "NO" TO FLG.
           IF XU(1:1) = "a" AND XU(4:1) = "z" AND XU(5:2) = SPACES
               MOVE "YES" TO FLG
           END-IF.
           DISPLAY "WIDTH=" FLG.
           COMPUTE O1 = FUNCTION ORD(XU(2:1)).
           COMPUTE O2 = FUNCTION ORD(XU(3:1)).
           MOVE O1 TO O1-E
           MOVE O2 TO O2-E
           DISPLAY "BE=" O1-E " " O2-E.
           MOVE "NO" TO FLG.
           IF XU = XC AND XU = XB
               MOVE "YES" TO FLG
           END-IF.
           DISPLAY "IDENT=" FLG.
           MOVE "NO" TO FLG.
           MOVE -9999 TO RNG.
           IF RNG = -9999
               MOVE 9999 TO RNG
               IF RNG = 9999
                   MOVE "YES" TO FLG
               END-IF
           END-IF.
           DISPLAY "HOLD=" FLG.
           MOVE "NO" TO FLG.
           ADD 1 TO RNG
               ON SIZE ERROR MOVE "YES" TO FLG
           END-ADD.
           MOVE "NO" TO FL2.
           IF RNG = 9999
               MOVE "YES" TO FL2
           END-IF.
           DISPLAY "SIZE=" FLG " KEEP=" FL2.
           EXIT PROGRAM.
       END PROGRAM G85BF1206.
      *>--- test
      *> id: g85_bf13_01
      *> rules: [1985-GR-VI.5.14.4-5, 1985-GR-VI.5.14.4-6]
      *> accept: [85]
      *>---
      *> §1985:VI.5.14.4 GR5 - USAGE IS DISPLAY, explicit at the
      *> elementary level (REC-E) and at the group level (REC-G), puts
      *> the item in standard data format (decimal digits as characters)
      *> aligned on a character boundary: the 4-character view shows the
      *> 1-character item then the 3 digits with no slack (E=, G= lines).
      *> §1985:VI.5.14.4 GR6 - no USAGE on the item or its group (REC-I)
      *> is implicitly DISPLAY: its view is the same characters as the
      *> explicit one (I= lines and the SAME line).
      *> A leg fails if a numeric DISPLAY item is held in a binary or
      *> other non-character form, if it is padded to a word boundary,
      *> or if the implicit usage differs from the explicit one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1301.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-I.
           05  GRP-I.
               10  I-ALF       PIC X     VALUE "A".
               10  I-NUM       PIC 9(3)  VALUE 123.
           05  VIEW-I REDEFINES GRP-I PIC X(4).
       01  REC-E.
           05  GRP-E.
               10  E-ALF       PIC X     USAGE IS DISPLAY VALUE "A".
               10  E-NUM       PIC 9(3)  USAGE DISPLAY VALUE 123.
           05  VIEW-E REDEFINES GRP-E PIC X(4).
       01  REC-G.
           05  GRP-G           USAGE IS DISPLAY.
               10  G-ALF       PIC X     VALUE "A".
               10  G-NUM       PIC 9(3)  VALUE 123.
           05  VIEW-G REDEFINES GRP-G PIC X(4).
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "I=" VIEW-I.
           DISPLAY "E=" VIEW-E.
           DISPLAY "G=" VIEW-G.
           MOVE 456 TO I-NUM.
           MOVE 456 TO E-NUM.
           DISPLAY "I=" VIEW-I.
           DISPLAY "E=" VIEW-E.
           IF VIEW-I = VIEW-E
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT".
           EXIT PROGRAM.
       END PROGRAM G85BF1301.
      *>--- test
      *> id: 1985-GR-VI_5_14_4-6
      *> rules: [1985-GR-VI.5.14.4-6]
      *> accept: [85]
      *>---
      *> §1985:VI.5.14.4 GR6 (THE USAGE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGDSP.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  GRP-NUM  PIC 9(3) VALUE 123.
           05  GRP-ALF  PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY GRP.
           EXIT PROGRAM.
       END PROGRAM USGDSP.
      *>--- test
      *> id: g85_bf13_02
      *> rules: [1985-GR-VI.5.14.4-7]
      *> accept: [85]
      *>---
      *> §1985:VI.5.14.4 GR7 - a USAGE IS INDEX item holds a value that
      *> corresponds to an occurrence number of a table element: an
      *> index-name's position saved in IDX-1 and restored later selects
      *> the same element, an index data item copied to another keeps
      *> it, and the two compare equal. The representation itself is the
      *> implementor's and is never shown (§1985:VI.5.14.3 SR5 confines
      *> explicit references to SET, SEARCH and relation conditions).
      *> A leg fails if the saved value does not map back to occurrence
      *> 4 (DDD, 4) or 2 (BBB), or if a copy compares unequal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1302.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAB-V               PIC X(15) VALUE "AAABBBCCCDDDEEE".
       01  TAB REDEFINES TAB-V.
           05  T-E             PIC X(3) OCCURS 5 TIMES INDEXED BY TX.
       01  IDX-1               USAGE IS INDEX.
       01  IDX-2               INDEX.
       01  W-N                 PIC 9.
       01  W-N-E PIC X.
       PROCEDURE DIVISION.
       P-MAIN.
           SET TX TO 4.
           SET IDX-1 TO TX.
           SET TX TO 1.
           SET TX TO IDX-1.
           DISPLAY T-E (TX).
           SET IDX-2 TO IDX-1.
           IF IDX-2 = IDX-1
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL".
           SET TX TO 1.
           SET TX TO IDX-2.
           SET W-N TO TX.
           MOVE W-N TO W-N-E
           DISPLAY W-N-E.
           SET TX DOWN BY 2.
           SET IDX-1 TO TX.
           SET TX TO 5.
           SET TX TO IDX-1.
           DISPLAY T-E (TX).
           EXIT PROGRAM.
       END PROGRAM G85BF1302.
      *>--- test
      *> id: 1985-GR-VI_5_14_4-8
      *> rules: [1985-GR-VI.5.14.4-8]
      *> accept: [85]
      *>---
      *> §1985:VI.5.14.4 GR8 (THE USAGE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR8TEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  G1.
           05  ID1 USAGE IS INDEX.
           05  F1 PIC X VALUE "A".
       01  G2.
           05  ID2 USAGE IS INDEX.
           05  F2 PIC X VALUE "B".
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 3.
           SET ID1 TO IX.
           MOVE G1 TO G2.
           SET IX TO 1.
           SET IX TO ID2.
           SET N TO IX.
           MOVE N TO N-E
           DISPLAY N-E.
           DISPLAY F2.
           EXIT PROGRAM.
       END PROGRAM GR8TEST.
      *>--- test
      *> id: 1985-GR-VI_5_14_4-9
      *> rules: [1985-GR-VI.5.14.4-9]
      *> accept: [85]
      *>---
      *> §1985:VI.5.14.4 GR9 (THE USAGE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PACKED.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P1    PIC 9 USAGE IS PACKED-DECIMAL VALUE 9.
       01  P4    PIC S9(4) PACKED-DECIMAL VALUE -9999.
       01  P7    PIC 9(7) USAGE PACKED-DECIMAL VALUE 9999999.
       01  P18   PIC S9(18) PACKED-DECIMAL.
       01  PV    PIC S9(5)V9(4) PACKED-DECIMAL VALUE -99999.9999.
       01  PX    PIC SV9(6) PACKED-DECIMAL.
       01  G-A.
           05 GA-1  PIC S9(3) PACKED-DECIMAL.
           05 GA-2  PIC S9(18) PACKED-DECIMAL.
           05 GA-3  PIC 9(6) PACKED-DECIMAL.
       01  G-B.
           05 GB-1  PIC S9(3) PACKED-DECIMAL.
           05 GB-2  PIC S9(18) PACKED-DECIMAL.
           05 GB-3  PIC 9(6) PACKED-DECIMAL.
       01  E1    PIC 9.
       01  E4    PIC -9(4).
       01  E7    PIC 9(7).
       01  E18   PIC -9(18).
       01  EV    PIC -9(5).9(4).
       01  EF    PIC -.9(6).
       01  E3    PIC -9(3).
       01  E6    PIC 9(6).
       01  E1-E PIC X.
       01  E7-E PIC ZZZZZZ9.
       01  E6-E PIC ZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE P1 TO E1.
           MOVE E1 TO E1-E
           DISPLAY "P1 " E1-E.
           MOVE P4 TO E4.
           DISPLAY "P4 " E4.
           ADD 9999 TO P4.
           ADD 9999 TO P4.
           MOVE P4 TO E4.
           DISPLAY "P4 " E4.
           MOVE P7 TO E7.
           MOVE E7 TO E7-E
           DISPLAY "P7 " E7-E.
           MOVE 999999999999999998 TO P18.
           ADD 1 TO P18.
           MOVE P18 TO E18.
           DISPLAY "P18 " E18.
           MULTIPLY -1 BY P18.
           MOVE P18 TO E18.
           DISPLAY "P18 " E18.
           MOVE PV TO EV.
           DISPLAY "PV " EV.
           SUBTRACT -199999.9998 FROM PV.
           MOVE PV TO EV.
           DISPLAY "PV " EV.
           MOVE .999999 TO PX.
           MOVE PX TO EF.
           DISPLAY "PX " EF.
           SUBTRACT 1.999998 FROM PX.
           MOVE PX TO EF.
           DISPLAY "PX " EF.
           MOVE -999 TO GA-1.
           MOVE -999999999999999999 TO GA-2.
           MOVE 999999 TO GA-3.
           MOVE 0 TO GB-1 GB-2 GB-3.
           MOVE G-A TO G-B.
           MOVE GB-1 TO E3.
           MOVE GB-2 TO E18.
           MOVE GB-3 TO E6.
           MOVE E6 TO E6-E
           DISPLAY "GB " E3 " " E18 " " E6-E.
           IF GA-2 = P18 AND GB-2 = GA-2 AND GB-1 < P4
               DISPLAY "COMPARE OK"
           ELSE
               DISPLAY "COMPARE WRONG".
           EXIT PROGRAM.
       END PROGRAM PACKED.
      *>--- test
      *> id: g85_f10_01
      *> rules: [1985-SR-VI.5.14.3-1, 1985-SR-VI.5.14.3-2, 1985-SR-VI.5.14.3-4, 1985-GR-VI.5.14.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.14.3 SR1 - USAGE written in a level 77, a level 01
      *>   group, a level 05 group and level 05/10 elementary entries.
      *> §1985:VI.5.14.3 SR2 - a group USAGE repeated in a subordinate
      *>   group (CMP-SUB) and a subordinate elementary item (CA, CC, DA)
      *>   with the same usage.
      *> §1985:VI.5.14.3 SR4 - "COMP is an abbreviation for
      *>   COMPUTATIONAL": CMP-GRP says COMP, CMP-SUB and CC say
      *>   COMPUTATIONAL; SR2's "same usage" holds only through SR4.
      *> §1985:VI.5.14.4 GR1 - "it applies to each elementary item in
      *>   the group": I1 and I2 carry no USAGE and no PICTURE; they are
      *>   index data items only because IDX-GRP's USAGE INDEX applies
      *>   to them, so SET and the relation condition on them hold
      *>   occurrence numbers (lines 1-4).
      *> Fails if: the pin refuses COMP beside COMPUTATIONAL (SR2/SR4),
      *>   refuses the pictureless I1/I2 (GR1), or any value differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1001.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  W77 PIC S9(4) USAGE IS COMPUTATIONAL VALUE -17.
       01  TBL-AREA.
           05  TBL-VALS PIC X(5) VALUE "ABCDE".
           05  TBL-R REDEFINES TBL-VALS.
               10  TBL PIC X OCCURS 5 TIMES INDEXED BY X1.
       01  IDX-GRP USAGE IS INDEX.
           05  I1.
           05  I2.
       01  CMP-GRP USAGE IS COMP.
           05  CMP-SUB USAGE IS COMPUTATIONAL.
               10  CA PIC S9(4) USAGE COMP.
               10  CB PIC 9(3).
           05  CC PIC S9(5) COMPUTATIONAL.
       01  DSP-GRP USAGE DISPLAY.
           05  DA PIC X(3) USAGE IS DISPLAY.
           05  DB PIC 9(2).
       01  OUT-N PIC -9(5).
       PROCEDURE DIVISION.
       P-MAIN.
           SET X1 TO 4.
           SET I1 TO X1.
           SET X1 TO 2.
           SET I2 TO X1.
           SET X1 TO I1.
           DISPLAY "GR1 I1 " TBL (X1).
           SET X1 TO I2.
           DISPLAY "GR1 I2 " TBL (X1).
           IF I1 = I2
               DISPLAY "GR1 I1=I2"
           ELSE
               DISPLAY "GR1 I1<>I2".
           SET I2 TO I1.
           IF I1 = I2
               DISPLAY "GR1 I1=I2"
           ELSE
               DISPLAY "GR1 I1<>I2".
           MOVE -1234 TO CA.
           MOVE 567 TO CB.
           COMPUTE CC = CA - CB.
           MOVE CC TO OUT-N.
           DISPLAY "SR2 CC " OUT-N.
           ADD W77 TO CC.
           MOVE CC TO OUT-N.
           DISPLAY "SR1 CC " OUT-N.
           MOVE "XYZ" TO DA.
           MOVE 7 TO DB.
           DISPLAY "SR2 DSP " DSP-GRP.
           EXIT PROGRAM.
       END PROGRAM G85F1001.
      *>--- test
      *> id: pb5849_comp_under_binary_group_85
      *> rules: [1985-SR-VI.5.14.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5849 (the ruling: kb/Work/PB5683/
      *> 2026-11-16-ruling-same-usage.md). §1985:VI.5.14.3 SR2: a
      *> usage written for a group may be written for a subordinate,
      *> "but the same usage must be specified". A usage is a manner of
      *> representation (§1985:VI.5.14.4 GR2: "The USAGE clause
      *> specifies the manner in which a data item is represented in
      *> the storage of a computer"), and the determination
      *> (docs/conformance/7/DOC-A.1-208.md) represents COMPUTATIONAL
      *> as BINARY, so E1 under the BINARY group G specifies the same
      *> usage and the program is legal; GnuCOBOL gives both words one
      *> usage. The value moved is 1 and a signed fixed-point item
      *> displays with its sign first (DOC-A.1-56), so the line is
      *> +0001. A compiler that compared the words as written would
      *> refuse the program and print nothing. The control,
      *> pb5849_packed_under_binary_group_refused_85, is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5849U2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE BINARY.
          05 S.
             10 E1 PIC S9(4) USAGE COMPUTATIONAL.
       01  E1-E PIC +9999.
       PROCEDURE DIVISION.
       P0.
           MOVE 1 TO E1.
           MOVE E1 TO E1-E
           DISPLAY E1-E.
           EXIT PROGRAM.
       END PROGRAM PB5849U2.
      *>--- test
      *> id: pb5849_packed_under_binary_group_refused_85
      *> rules: [1985-SR-VI.5.14.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5849, the control of
      *> pb5849_comp_under_binary_group_85. §1985:VI.5.14.3 SR2: a
      *> subordinate of a group whose USAGE is written may repeat it,
      *> "but the same usage must be specified". BINARY and
      *> PACKED-DECIMAL are two manners of representation
      *> (§1985:VI.5.14.4 GR2), so E2 under the BINARY group H breaks
      *> the rule and WiseOwl refuses it at 85 with COBOL1927; a
      *> compiler that accepts it fails. The group G above it, a
      *> COMPUTATIONAL item under BINARY, is legal by the determination
      *> of docs/conformance/7/DOC-A.1-208.md and is not the refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5849U1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE BINARY.
          05 S.
             10 E1 PIC S9(4) USAGE COMPUTATIONAL.
       01 H USAGE BINARY.
          05 E2 PIC S9(4) USAGE PACKED-DECIMAL.
       PROCEDURE DIVISION.
       P0.
           MOVE 1 TO E1.
           DISPLAY E1.
           STOP RUN.
