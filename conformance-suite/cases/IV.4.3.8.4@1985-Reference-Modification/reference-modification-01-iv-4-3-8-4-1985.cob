      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IV_4_3_8_4_2
      *> rules: [1985-FMT-IV.4.3.8.4.2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.4.2 (Reference Modification). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ALPHA            PIC X(10) VALUE "ABCDEFGHIJ".
       01  WS-LOWER            PIC X(6)  VALUE "pqrstu".
       01  WS-POS              PIC 9     VALUE 3.
       01  WS-LEN              PIC 9     VALUE 2.
       01  WS-OUT              PIC X(4)  VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-ALPHA (2:3).
           DISPLAY WS-ALPHA (8:).
           DISPLAY WS-ALPHA (WS-POS + 1:WS-LEN * 2).
           DISPLAY FUNCTION UPPER-CASE (WS-LOWER) (2:3).
           DISPLAY FUNCTION UPPER-CASE (WS-LOWER) (5:).
           DISPLAY FUNCTION REVERSE (WS-ALPHA) (WS-POS:WS-LEN).
           MOVE FUNCTION LOWER-CASE (WS-ALPHA) (WS-LEN:WS-POS)
               TO WS-OUT.
           DISPLAY WS-OUT "|".
           EXIT PROGRAM.
       END PROGRAM REFMOD1.
      *>--- test
      *> id: g85_bf04_04
      *> rules: [1985-GR-IV.4.3.8.4.4-2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.4.4 GR2 - numeric, numeric edited, alphabetic
      *> and
      *> alphanumeric edited items reference-modified as alphanumeric
      * Each of the four categories GR2 names is "operated upon for
      * purposes of reference modification as if it were redefined as an
      * alphanumeric data item of the same size": its characters,
      * positions counted from the left, are selected and stored as
      * characters. N5 9(5) 12345: (2:3) = 234. NS S9(3) SIGN LEADING
      * SEPARATE -12 is -012 and its sign has an ordinal position (GR1):
      * (1:2) = -0. NE ZZ9.99 holding 3.5 is " 3.50": (3:4) = 3.50. AL
      * A(5) HELLO: (2:3) = ELL. AE XX/XX holding ABCD is AB/CD: (3:3) =
      * /CD. As receivers no conversion or editing happens: "9" into
      * N5(1:1) gives 92345, "X" into NE(1:1) gives "X 3.50", "Z" into
      * AL(5:1) gives HELLZ. An implementation that selected digits of
      * the value (not characters) fails NS; one that edited on receipt
      * fails NENEW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0404.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N5 PIC 9(5) VALUE 12345.
       01 NS PIC S9(3) SIGN LEADING SEPARATE VALUE -12.
       01 NE PIC ZZ9.99.
       01 AL PIC A(5) VALUE "HELLO".
       01 AE PIC XX/XX.
       01 W-X5 PIC X(5).
       01  N5-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE N5 (2:3) TO W-X5.
           DISPLAY "N5=[" W-X5 "]".
           MOVE NS (1:2) TO W-X5.
           DISPLAY "NS=[" W-X5 "]".
           MOVE 3.5 TO NE.
           MOVE NE (3:4) TO W-X5.
           DISPLAY "NE=[" W-X5 "]".
           MOVE AL (2:3) TO W-X5.
           DISPLAY "AL=[" W-X5 "]".
           MOVE "ABCD" TO AE.
           MOVE AE (3:3) TO W-X5.
           DISPLAY "AE=[" W-X5 "]".
           MOVE "9" TO N5 (1:1).
           MOVE N5 TO N5-E
           DISPLAY "N5NEW=" N5-E.
           MOVE "X" TO NE (1:1).
           DISPLAY "NENEW=[" NE "]".
           MOVE "Z" TO AL (5:1).
           DISPLAY "ALNEW=" AL.
           EXIT PROGRAM.
       END PROGRAM G85BF0404.
      *>--- test
      *> id: g85_bf05_01
      *> rules: [1985-GR-IV.4.3.8.4.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION MAX/ORD-MIN) and fixes none:
      *> without a PROGRAM COLLATING SEQUENCE clause "the program
      *> collating sequence is the native collating sequence"
      *> (§1985:VI.4.4.4 GR6), which the implementor defines, so the
      *> value read (and the order, where the function compares) is the
      *> implementor's and no portable program observes it. FUNCTION
      *> MAX compares "according to the rules for simple conditions"
      *> (§1989:A.2.23.4 RV1). FUNCTION ORD-MIN compares "according to
      *> the rules for simple conditions" (§1989:A.2.33.4 RV2). No
      *> portable program observes the expected lines, so the test
      *> stays out of the portable suite and WiseOwl alone runs it.
      * §1985:IV.4.3.8.4.4 GR3 - the order in which a reference modifier
      *    is evaluated, one leg per lettered branch:
      * a. S (K) (K:1) selects the K-th character of the K-th element
      *    (A1). "the reference-modifier is applied to each of the
      *    implicitly specified elements of the table" for an ALL
      *    subscript: MAX and ORD-MIN over S (ALL) (n:1) compare one
      *    character of each element, so a modifier applied once to the
      *    whole table, or not at all, gives another answer (A2 Z not
      *    CAX; A3 2 not 1). Z (K) (K:1) as the second receiver of MOVE:
      *    K is moved first, then the subscript and the modifier are
      *    both evaluated (A4).
      * b. X (K:1) has no subscript: its modifier is "evaluated at the
      *    time subscripting would be evaluated" - for a MOVE receiver
      *    immediately before the move to it (§1985:VI.6.19.4 GR2), so
      *    after K = 4 (B1).
      * c. "reference modification is evaluated immediately after
      *    evaluation of the function": REVERSE ("abcde") (1:2) is "ed";
      *    a modifier applied to the argument first would give "ba"
      *    (C1).
      * §1989:A.2.2 AR4 - the ALL subscript in a repeated argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0501.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S-TBL.
           02  S           PIC X(3) OCCURS 3 TIMES.
       01  Z-TBL.
           02  Z           PIC X(4) OCCURS 4 TIMES.
       01  K               PIC 9 VALUE 1.
       01  N               PIC 9.
       01  X               PIC X(5) VALUE "abcde".
       01  R1              PIC X.
       01  R3              PIC X(3).
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE "AZB" TO S (1).
           MOVE "BCA" TO S (2).
           MOVE "CAX" TO S (3).
           MOVE 2 TO K.
           MOVE S (K) (K:1) TO R1.
           DISPLAY "A1=" R1.
           MOVE FUNCTION MAX (S (ALL) (2:1)) TO R1.
           DISPLAY "A2=" R1.
           COMPUTE N = FUNCTION ORD-MIN (S (ALL) (3:1)).
           MOVE N TO N-E
           DISPLAY "A3=" N-E.
           MOVE ALL "." TO Z-TBL.
           MOVE 1 TO K.
           MOVE 3 TO K Z (K) (K:1).
           DISPLAY "A4=" Z-TBL.
           MOVE 1 TO K.
           MOVE 4 TO K X (K:1).
           DISPLAY "B1=" X.
           MOVE FUNCTION REVERSE ("abcde") (1:2) TO R3.
           DISPLAY "C1=[" R3 "]".
           EXIT PROGRAM.
       END PROGRAM G85BF0501.
      *>--- test
      *> id: pb5209_all_subscript_reference_modified_85
      *> rules: [1985-GR-IV.4.3.8.4.4-3, 1985-FMT-IV.4.3.8.4.2, 1985-FMT-IV.4.3.8.5.2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION MAX/MIN) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION MAX compares
      *> "according to the rules for simple conditions" (§1989:A.2.23.4
      *> RV1). FUNCTION MIN compares "according to the rules for simple
      *> conditions" (§1989:A.2.27.4 RV1). No portable program observes
      *> the expected lines, so the test stays out of the portable
      *> suite and WiseOwl alone runs it.
      *> kb/Work PB5209. §1985:IV.4.3.8.5.2 prints the identifier as
      *> data-name-1 [qualifiers] [({subscript} ...)] [reference-
      *> modifier]; §1985:IV.4.3.8.2.3 SR7: "The subscript ALL may be
      *> used only when the subscripted identifier is used as a function
      *> argument"; §1985:IV.4.3.8.4.4 GR3: "If an ALL subscript is
      *> specified for an operand, the reference-modifier is applied to
      *> each of the implicitly specified elements of the table".
      *> TE holds ABC DEF GHI, NE 419 275 638, C2 PQ RS / TU VW.
      *>   MAX (TE (ALL) (2:1))          B E H        -> H  (was COBOL2363)
      *>   MAX (TE OF TT (ALL) (2:1))    qualified    -> H
      *>   MIN (TE (ALL) (K:)), K = 2    BC EF HI     -> BC (no length)
      *>   MAX (NE (ALL) (3:1))          9 5 8        -> 9  (a DISPLAY
      *>                                 numeric element, SR1)
      *>   MIN (C2 (ALL ALL) (2:1))      Q S U W      -> Q
      *>   MAX (C2 (1 ALL) (1:1) "A")    P R A        -> R
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5209A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TT.
           05 TE PIC X(3) OCCURS 3.
       01  TN.
           05 NE PIC 9(3) OCCURS 3.
       01  T2.
           05 R2 OCCURS 2.
              10 C2 PIC X(2) OCCURS 2.
       01  W PIC X(3).
       01  K PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCDEFGHI" TO TT.
           MOVE "419275638" TO TN.
           MOVE "PQRSTUVW" TO T2.
           MOVE FUNCTION MAX (TE (ALL) (2:1)) TO W.
           DISPLAY "REFMOD [" W "]".
           MOVE FUNCTION MAX (TE OF TT (ALL) (2:1)) TO W.
           DISPLAY "QUAL [" W "]".
           MOVE FUNCTION MIN (TE (ALL) (K:)) TO W.
           DISPLAY "OPEN [" W "]".
           MOVE FUNCTION MAX (NE (ALL) (3:1)) TO W.
           DISPLAY "NUM [" W "]".
           MOVE FUNCTION MIN (C2 (ALL ALL) (2:1)) TO W.
           DISPLAY "TWO [" W "]".
           MOVE FUNCTION MAX (C2 (1 ALL) (1:1) "A") TO W.
           DISPLAY "MIX [" W "]".
           EXIT PROGRAM.
       END PROGRAM PB5209A.
      *>--- test
      *> id: 1985-GR-IV_4_3_8_4_4-4
      *> rules: [1985-GR-IV.4.3.8.4.4-4]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.4.4 GR4 (Reference Modification). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the witness-drafting
      *> pass (a rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X(10) VALUE "ABCDEFGHIJ".
       01  WS-L PIC X(10) VALUE "klmnopqrst".
       01  WS-P PIC 99 VALUE 2.
       01  WS-N PIC 99 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-X (3:4).
           DISPLAY WS-X (8:).
           DISPLAY WS-X (1:1).
           DISPLAY WS-X (10:1).
           DISPLAY WS-X (WS-P + 1:WS-N * 2).
           DISPLAY WS-X (WS-P * 4:).
           DISPLAY FUNCTION UPPER-CASE (WS-L) (WS-P:WS-N).
           DISPLAY FUNCTION UPPER-CASE (WS-L) (9:).
           MOVE "**" TO WS-X (WS-N + 1:WS-P).
           DISPLAY WS-X "|".
           MOVE "#" TO WS-X (9:).
           DISPLAY WS-X "|".
           EXIT PROGRAM.
       END PROGRAM REFMOD.
      *>--- test
      *> id: pb5881-refmod-alphabetic-numeric-test-85
      *> rules: [1985-GR-IV.4.3.8.4.4-5]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.4.4 GR5: a reference-modified item has "the
      *> same class and category as that defined for the data item
      *> referenced by data-name-1" (only numeric, numeric edited and
      *> alphanumeric edited become alphanumeric), so AB (1:2) is
      *> alphabetic, and §1985:VI.6.3.1.2: "The NUMERIC test cannot be
      *> used with an item whose data description describes the item
      *> as alphabetic" (kb/Work PB5881). A compiler that accepts
      *> line 23 fails; the unsliced twin is pb5122-numeric-alphabetic-
      *> item-at-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5881RA85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AB PIC A(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       P0.
           IF AB (1:2) NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
      *>--- test
      *> id: pb5780_refmod_numeric_compares_as_characters_85
      *> rules: [1985-GR-IV.4.3.8.4.4-5, 1985-GR-IV.4.3.8.4.4-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5780 - a reference-modified numeric item is class
      *> and category alphanumeric. §1985:IV.4.3.8.4.4 GR5: "the
      *> categories numeric, numeric edited, and alphanumeric edited
      *> are considered class and category alphanumeric"; GR2: the
      *> evaluation is "as if it were redefined" as an alphanumeric
      *> item. A relation with a numeric operand is then the
      *> nonnumeric comparison (§1985:VI.6.3.1.1.2: "For nonnumeric
      *> operands, or one numeric and one nonnumeric operand, a
      *> comparison is made with respect to a specified collating
      *> sequence of characters"): the integer is compared as its
      *> characters, the shorter operand padded with spaces.
      *> Why each leg can fail (the defect compared the inner item's
      *> numeric value):
      *>   RM=5    "005" with "5  " - unequal: NO (was YES).
      *>   RM2=5   "05" with "5 " - unequal: NO (was YES).
      *>   RM>5    "123" with "5  " - "1" precedes "5": NO (was YES).
      *>   RM=X3   "005" with "5  " (an X(3) item): NO.
      *>   RM=ZERO "005" with "000": NO.
      *>   RM=LIT  "005" with "005": YES.
      *>   RM=N3   "005" with N3 as characters "005": YES.
      *>   EVALUATE N3 (1:3) WHEN 5: "005" with "5": the OTHER arm.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5780RM85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N3 PIC 9(3) VALUE 5.
       01 N5 PIC 9(3) VALUE 123.
       01 X3 PIC X(3) VALUE "5".
       PROCEDURE DIVISION.
       P1.
           IF N3 (1:3) = 5 DISPLAY "RM=5 YES" ELSE DISPLAY "RM=5 NO".
           IF N3 (2:2) = 5 DISPLAY "RM2=5 YES"
               ELSE DISPLAY "RM2=5 NO".
           IF N5 (1:3) > 5 DISPLAY "RM>5 YES" ELSE DISPLAY "RM>5 NO".
           IF N3 (1:3) = X3 DISPLAY "RM=X3 YES"
               ELSE DISPLAY "RM=X3 NO".
           IF N3 (1:3) = ZERO DISPLAY "RM=ZERO YES"
               ELSE DISPLAY "RM=ZERO NO".
           IF N3 (1:3) = "005" DISPLAY "RM=LIT YES"
               ELSE DISPLAY "RM=LIT NO".
           IF N3 (1:3) = N3 DISPLAY "RM=N3 YES"
               ELSE DISPLAY "RM=N3 NO".
           EVALUATE N3 (1:3)
               WHEN 5 DISPLAY "EV 5"
               WHEN OTHER DISPLAY "EV OTHER"
           END-EVALUATE.
           EXIT PROGRAM.
       END PROGRAM PB5780RM85.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_4_3-1
      *> rules: [1985-SR-IV.4.3.8.4.3-1]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.4.3 SR1 (Reference Modification). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL1647 there; a compiler that accepts it
      *> fails. Placed from written and run by the witness-drafting pass
      *> (a rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFUSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D1 PIC 9(4) USAGE DISPLAY VALUE 1234.
       01  B1 PIC 9(4) USAGE BINARY VALUE 1234.
       01  X1 PIC X(2) VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-1.
           MOVE D1 (3:2) TO X1.
           DISPLAY X1.
           MOVE B1 (1:2) TO X1.
           DISPLAY X1.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_4_3-3
      *> rules: [1985-SR-IV.4.3.8.4.3-3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.4.3 SR3 (Reference Modification). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the witness-drafting
      *> pass (a rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFANY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC X(8) VALUE "ABCDEFGH".
       01  G1.
           02  E1 OCCURS 3 TIMES PIC X(4).
       01  G2.
           02  F2 PIC X(4) VALUE "wxyz".
       01  G3.
           02  F2 PIC X(4) VALUE "QRST".
       01  W1 PIC X(8) VALUE SPACE.
       01  I1 PIC 9 VALUE 2.
       01  CNT PIC 9(2) VALUE 0.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-1.
           MOVE A1 (2:3) TO W1.
           DISPLAY W1 "|".
           MOVE A1 (6:) TO W1.
           DISPLAY W1 "|".
           DISPLAY A1 (I1 + 1:I1 * 2).
           MOVE "ABCDWXYZMNOP" TO G1.
           DISPLAY E1 (2) (2:2) "-" F2 OF G3 (3:2).
           IF A1 (3:2) = "CD"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL".
           IF A1 (1:4) IS ALPHABETIC
               DISPLAY "ALPHABETIC"
           ELSE
               DISPLAY "NOT ALPHABETIC".
           MOVE "12" TO A1 (4:2).
           DISPLAY A1.
           IF A1 (4:2) IS NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC".
           MOVE "AXBXCXDX" TO A1.
           INSPECT A1 (1:4) TALLYING CNT FOR ALL "X".
           MOVE CNT TO CNT-E
           DISPLAY CNT-E.
           INSPECT A1 (5:4) REPLACING ALL "X" BY "-".
           DISPLAY A1.
           MOVE SPACE TO W1.
           STRING A1 (1:2) A1 (7:2) DELIMITED BY SIZE INTO W1.
           DISPLAY W1 "|".
           DISPLAY FUNCTION UPPER-CASE (F2 OF G2 (2:2)) (2:1).
           EXIT PROGRAM.
       END PROGRAM REFANY.
      *>--- test
      *> id: g85_f04_09
      *> rules: [1985-SR-IV.4.3.8.4.3-4]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.4.3 SR4 - "Data-name-1 may be qualified or
      *> subscripted." Each leg reference-modifies a qualified, a
      *> subscripted, or a qualified and subscripted data-name, as a sender
      *> and as a receiver (SR3: allowed wherever an alphanumeric identifier
      *> is). NM is declared in G1 ("ABCDEF") and G2 ("UVWXYZ"); CELL in G3
      *> (a two-row table "PQR","STU") and G4. Q1: NM OF G1 (2:3) is BCD.
      *> Q2: NM IN G2 (4:) is XYZ (length omitted: to the end). S1: TE (2)
      *> (3:2) is BB. QS: CELL OF G3 (2) (1:2) is ST. R1: MOVE to NM OF G2
      *> (1:2) gives **WXYZ. R2: MOVE to TE (3) (4:1) gives CCC#. A compiler
      *> that refused the qualifier or subscript before the modifier, or
      *> applied the modifier to the wrong item, fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0409.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  NM  PIC X(6) VALUE "ABCDEF".
       01  G2.
           05  NM  PIC X(6) VALUE "UVWXYZ".
       01  TBV PIC X(12) VALUE "AAAABBBBCCCC".
       01  TB REDEFINES TBV.
           05  TE  PIC X(4) OCCURS 3 TIMES.
       01  G3V PIC X(6) VALUE "PQRSTU".
       01  G3 REDEFINES G3V.
           05  RW OCCURS 2 TIMES.
               10  CELL PIC X(3).
       01  G4.
           05  CELL PIC X(3) VALUE "ZZZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "Q1 " NM OF G1 (2:3).
           DISPLAY "Q2 " NM IN G2 (4:).
           DISPLAY "S1 " TE (2) (3:2).
           DISPLAY "QS " CELL OF G3 (2) (1:2).
           MOVE "**" TO NM OF G2 (1:2).
           DISPLAY "R1 " NM OF G2.
           MOVE "#" TO TE (3) (4:1).
           DISPLAY "R2 " TE (3).
           EXIT PROGRAM.
       END PROGRAM G85F0409.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_4_3-5
      *> rules: [1985-SR-IV.4.3.8.4.3-5]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.4.3 SR5 (Reference Modification). A refusal: the
      *> rule forbids line 13 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL1629 there; a compiler that accepts it
      *> fails. Placed from written and run by the witness-drafting pass
      *> (a rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RM85SR5.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A                PIC X(4) VALUE "abcd".
       01  WS-B                PIC X(2) VALUE SPACES.
       01  WS-N                PIC 9(4) VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (WS-A) (2:2) TO WS-B.
           DISPLAY WS-B.
           COMPUTE WS-N = FUNCTION ORD (WS-B (1:1)) (1:1).
           DISPLAY "DONE".
           STOP RUN.
