      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_6_3_1_1_1-p1
      *> rules: [1985-GR-VI.6.3.1.1.1-p1, 1985-GR-VI.6.3.1.1.1-p2, 1985-SR-VI.6.3.1.1-p1, 1985-SR-VI.6.3.1.1-p4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.1.1.1 p1; §1985:VI.6.3.1.1.1 p2; §1985:VI.6.3.1.1
      *> p1; §1985:VI.6.3.1.1 p4 (Relation Condition). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-10.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10REL.
      * 1985 VI.6.3.1.1: operand kinds, every relational operator of
      * Table 1, numeric comparison by algebraic value across usages,
      * group operand compared by the nonnumeric rules.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D3       PIC 9(3)        VALUE 5.
       01  B4       PIC S9(4) COMP  VALUE 5.
       01  P5       PIC S9(5)V99 COMP VALUE 5.
       01  NZ       PIC S9(3)       VALUE ZERO.
       01  NEGZ     PIC S9(3) SIGN LEADING SEPARATE VALUE ZERO.
       01  U1       PIC 9           VALUE 3.
       01  S1       PIC S9          VALUE -3.
       01  G.
           05  G1   PIC X(2)        VALUE "12".
       01  NUM2     PIC 99          VALUE 12.
       01  TB.
           05  TE   PIC 9 OCCURS 5 TIMES INDEXED BY IX IY.
       PROCEDURE DIVISION.
       P0.
           SET IX TO 2. SET IY TO 4.
           IF D3 = 5 DISPLAY "O1 T" ELSE DISPLAY "O1 F".
           IF 5 = D3 DISPLAY "O2 T" ELSE DISPLAY "O2 F".
           IF D3 + 1 = B4 * 2 - 4 DISPLAY "O3 T" ELSE DISPLAY "O3 F".
           IF IX < IY DISPLAY "O4 T" ELSE DISPLAY "O4 F".
           IF IX = 2 DISPLAY "O5 T" ELSE DISPLAY "O5 F".
           IF D3 IS GREATER THAN 4 DISPLAY "T1 T" ELSE DISPLAY "T1 F".
           IF D3 IS NOT GREATER THAN 4 DISPLAY "T2 T"
               ELSE DISPLAY "T2 F".
           IF D3 IS > 5 DISPLAY "T3 T" ELSE DISPLAY "T3 F".
           IF D3 IS NOT > 5 DISPLAY "T4 T" ELSE DISPLAY "T4 F".
           IF D3 IS LESS THAN 6 DISPLAY "T5 T" ELSE DISPLAY "T5 F".
           IF D3 IS NOT LESS THAN 6 DISPLAY "T6 T" ELSE DISPLAY "T6 F".
           IF D3 IS < 5 DISPLAY "T7 T" ELSE DISPLAY "T7 F".
           IF D3 IS NOT < 5 DISPLAY "T8 T" ELSE DISPLAY "T8 F".
           IF D3 IS EQUAL TO 5 DISPLAY "T9 T" ELSE DISPLAY "T9 F".
           IF D3 IS NOT EQUAL TO 5 DISPLAY "TA T" ELSE DISPLAY "TA F".
           IF D3 IS = 4 DISPLAY "TB T" ELSE DISPLAY "TB F".
           IF D3 IS NOT = 4 DISPLAY "TC T" ELSE DISPLAY "TC F".
           IF D3 IS GREATER THAN OR EQUAL TO 5 DISPLAY "TD T"
               ELSE DISPLAY "TD F".
           IF D3 IS >= 6 DISPLAY "TE T" ELSE DISPLAY "TE F".
           IF D3 IS LESS THAN OR EQUAL TO 5 DISPLAY "TF T"
               ELSE DISPLAY "TF F".
           IF D3 IS <= 4 DISPLAY "TG T" ELSE DISPLAY "TG F".
           IF D3 GREATER 4 DISPLAY "TH T" ELSE DISPLAY "TH F".
           IF D3 = B4 DISPLAY "N1 T" ELSE DISPLAY "N1 F".
           IF P5 = B4 DISPLAY "N2 T" ELSE DISPLAY "N2 F".
           IF D3 = 5.000 DISPLAY "N3 T" ELSE DISPLAY "N3 F".
           IF D3 = 0000005 DISPLAY "N4 T" ELSE DISPLAY "N4 F".
           MOVE -0 TO NEGZ.
           IF NZ = NEGZ DISPLAY "N5 T" ELSE DISPLAY "N5 F".
           IF NZ = -0 DISPLAY "N6 T" ELSE DISPLAY "N6 F".
           IF U1 > S1 DISPLAY "N7 T" ELSE DISPLAY "N7 F".
           IF U1 = 3 DISPLAY "N8 T" ELSE DISPLAY "N8 F".
           IF G = NUM2 DISPLAY "G1 T" ELSE DISPLAY "G1 F".
           IF G = "12 " DISPLAY "G2 T" ELSE DISPLAY "G2 F".
           EXIT PROGRAM.
       END PROGRAM S10REL.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_1_2-1
      *> rules: [1985-GR-VI.6.3.1.1.2-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.1.1.2 GR1 (Relation Condition). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NUM PIC 9(3) VALUE 12.
       01  SN  PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER
               VALUE -12.
       01  A4  PIC X(4) VALUE "-012".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NUM = "012"
               DISPLAY "EQUAL-1"
           ELSE
               DISPLAY "NOT-EQUAL-1".
           IF NUM = "12"
               DISPLAY "EQUAL-2"
           ELSE
               DISPLAY "NOT-EQUAL-2".
           IF SN = "012"
               DISPLAY "EQUAL-3"
           ELSE
               DISPLAY "NOT-EQUAL-3".
           IF SN = A4
               DISPLAY "EQUAL-4"
           ELSE
               DISPLAY "NOT-EQUAL-4".
           EXIT PROGRAM.
       END PROGRAM RELCOND.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_1_2-1-scaled
      *> rules: [1985-GR-VI.6.3.1.1.2-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5187. §1985:VI.6.3.1.1.2 GR1: "the numeric operand is
      *> treated as though it were moved to an elementary alphanumeric
      *> data item of the same size as the numeric data item (in terms
      *> of standard data format characters), and the content of this
      *> alphanumeric data item were then compared to the nonnumeric
      *> operand". PP is PIC 99PP, and "The scaling position character
      *> 'P' is not counted in the size of the data item"
      *> (§1985:VI.5.9.4 GR8), so it is two characters long and the
      *> temporary is two characters: the move sends the four digit
      *> positions 1200 (§1985:VI.6.19.4 GR4, "all digit positions
      *> specified with this symbol are considered to have the value
      *> zero and are counted in the size of the sending operand"), and
      *> the two character receiver keeps the leftmost two, 12. The
      *> relation is therefore the one T2 = "12" makes after MOVE PP TO
      *> T2: PP = "12" is true, and PP = "1200" compares 12 with 1200,
      *> the shorter operand extended on the right by spaces, so it is
      *> false. A compiler that compares the four digit image fails
      *> both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REL2S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP  PIC 99PP VALUE 1200.
       01  T2  PIC XX.
       01  T4  PIC X(4).
       PROCEDURE DIVISION.
       P1.
           MOVE PP TO T2.
           MOVE PP TO T4.
           DISPLAY "MOVE TO XX=[" T2 "] MOVE TO X(4)=[" T4 "]".
           IF PP = "12"
               DISPLAY "EQUAL 12"
           ELSE
               DISPLAY "NOT EQUAL 12".
           IF PP = "1200"
               DISPLAY "EQUAL 1200"
           ELSE
               DISPLAY "NOT EQUAL 1200".
           IF T2 = "12" DISPLAY "T2 EQUAL 12".
           EXIT PROGRAM.
       END PROGRAM REL2S.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_1_2-1-sign-separate
      *> rules: [1985-GR-VI.6.3.1.1.2-1, 1985-SR-IV.4.2.2.2.3-L3.2]
      *> accept: [85]
      *>---
      *> kb/Work PB5569. §1985:VI.6.3.1.1.2 GR1: the numeric operand
      *> "is treated as though it were moved to an elementary
      *> alphanumeric data item of the same size as the numeric data
      *> item (in terms of standard data format characters)". The S of
      *> a SIGN SEPARATE item "is counted in determining the size of
      *> the item" (§1985:VI.5.12.4 GR6), so the temporary has a
      *> position for the sign the move does not send.
      *> N1 is PIC S99PP SIGN TRAILING SEPARATE, size 3: the move sends
      *> the digit positions 1200 (P positions counted, §1985:VI.6.19.4
      *> GR4) into three characters, "120", the image MOVE N1 TO X3
      *> stores, so N1 = X3 is true before and after that MOVE.
      *> S4 and S6 are PIC S9(3) SIGN LEADING and TRAILING SEPARATE
      *> holding 121, size 4: the temporary is "121 ". S4 = "121" is
      *> true (the shorter operand is extended by spaces) and
      *> S4 = "1212" false. ALL "12" opposite them is "repeated
      *> character by character on the right until the size of the
      *> resultant string is greater than or equal to the number of
      *> character positions in the associated data item"
      *> (§1985:IV.4.2.2.2.3 GRL2.1): four positions, "1212", which is
      *> not "121 ", so both relations are false, in either order.
      *> U3 is PIC 9(3) holding 121 (size 3, no sign position):
      *> ALL "12" is "121" and the relation is true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REL2SS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1  PIC S99PP SIGN TRAILING SEPARATE VALUE -1200.
       01  X3  PIC X(3) VALUE "120".
       01  S4  PIC S9(3) SIGN LEADING SEPARATE VALUE 121.
       01  S6  PIC S9(3) SIGN TRAILING SEPARATE VALUE 121.
       01  U3  PIC 9(3) VALUE 121.
       PROCEDURE DIVISION.
       P1.
           IF N1 = X3 DISPLAY "N1 = X3 T" ELSE DISPLAY "N1 = X3 F".
           IF N1 = "12" DISPLAY "N1 = 12 T" ELSE DISPLAY "N1 = 12 F".
           MOVE N1 TO X3.
           DISPLAY "MOVE N1 TO X3 [" X3 "]".
           IF N1 = X3 DISPLAY "N1 = X3 T" ELSE DISPLAY "N1 = X3 F".
           IF S4 = "121" DISPLAY "S4 = 121 T" ELSE DISPLAY "S4 = 121 F".
           IF S4 = "1212" DISPLAY "S4 = 1212 T"
               ELSE DISPLAY "S4 = 1212 F".
           IF S4 = ALL "12" DISPLAY "S4 = ALL T"
               ELSE DISPLAY "S4 = ALL F".
           IF S6 = ALL "12" DISPLAY "S6 = ALL T"
               ELSE DISPLAY "S6 = ALL F".
           IF ALL "12" = S6 DISPLAY "ALL = S6 T"
               ELSE DISPLAY "ALL = S6 F".
           IF U3 = ALL "12" DISPLAY "U3 = ALL T"
               ELSE DISPLAY "U3 = ALL F".
           EVALUATE S4 WHEN "121 " DISPLAY "EVALUATE S4 121 T"
               WHEN OTHER DISPLAY "EVALUATE S4 121 F" END-EVALUATE.
           EXIT PROGRAM.
       END PROGRAM REL2SS.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_1_2-2
      *> rules: [1985-GR-VI.6.3.1.1.2-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.1.1.2 GR2 (Relation Condition). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the confirmation pass (the redraft of a
      *> WEAK or WRONG record, whose filed defect was fixed; re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELGRP.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1  PIC X VALUE "0".
           05  G2  PIC X VALUE "5".
       01  N   PIC 99 VALUE 5.
       01  SN  PIC S99 SIGN IS LEADING SEPARATE CHARACTER
               VALUE -5.
       01  H.
           05  H1  PIC X(3) VALUE "-05".
       PROCEDURE DIVISION.
       P1.
           IF N = G DISPLAY "EQUAL" ELSE DISPLAY "NOT EQUAL".
           MOVE " 5" TO G.
           IF N = G DISPLAY "EQUAL" ELSE DISPLAY "NOT EQUAL".
           IF SN = H DISPLAY "SIGNED EQUAL"
               ELSE DISPLAY "SIGNED NOT EQUAL".
           MOVE "05" TO H.
           IF SN = H DISPLAY "SIGNED EQUAL"
               ELSE DISPLAY "SIGNED NOT EQUAL".
           EXIT PROGRAM.
       END PROGRAM RELGRP.
      *>--- test
      *> id: pb5419-signed-literal-opposite-group
      *> rules: [1985-GR-VI.6.3.1.1.2-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5419. §1985:VI.6.3.1.1.2 GR2: "If the nonnumeric
      *> operand is a group item, the numeric operand is treated as
      *> though it were moved to a group item of the same size as the
      *> numeric data item (in terms of standard data format
      *> characters)", and the size of a numeric literal "in standard
      *> data format characters is equal to the number of digits"
      *> (§1985:IV.4.2.2.2.2 GR4). The literal -5 is one character,
      *> "5", and +5 and -12 are the digit runs 5 and 12 whatever the
      *> sign, the group image a MOVE of the literal to a group stores
      *> (MOVE -5 TO G2 leaves "5 "). Opposite a group of the same size
      *> the comparison is therefore equal for the group "5" and "5 "
      *> and "12 " and not equal for "-5" and "-12", with the literal
      *> on either side of the relation.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5419A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  G1A PIC X.
       01  G2.
           05  G2A PIC X(2).
       01  G3.
           05  G3A PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "5" TO G1A.
           IF G1 = -5 DISPLAY "A EQ" ELSE DISPLAY "A NE".
           MOVE "-5" TO G2A.
           IF G2 = -5 DISPLAY "B EQ" ELSE DISPLAY "B NE".
           IF -5 = G2 DISPLAY "C EQ" ELSE DISPLAY "C NE".
           MOVE "5 " TO G2A.
           IF G2 = -5 DISPLAY "D EQ" ELSE DISPLAY "D NE".
           IF G2 = +5 DISPLAY "E EQ" ELSE DISPLAY "E NE".
           IF +5 = G2 DISPLAY "F EQ" ELSE DISPLAY "F NE".
           MOVE "-12" TO G3A.
           IF G3 = -12 DISPLAY "G EQ" ELSE DISPLAY "G NE".
           MOVE "12 " TO G3A.
           IF G3 = -12 DISPLAY "H EQ" ELSE DISPLAY "H NE".
           IF G3 > -11 DISPLAY "I GT" ELSE DISPLAY "I NOT GT".
           MOVE -5 TO G2.
           DISPLAY "J [" G2 "]".
      * The same comparison nested in the ELSE of another condition.
           IF G1 = "X"
               DISPLAY "K EQ X"
           ELSE
               IF G2 = -5 DISPLAY "K EQ" ELSE DISPLAY "K NE"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM PB5419A.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_1_2-p2
      *> rules: [1985-GR-VI.6.3.1.1.2-p2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.1.1.2 p2 (Relation Condition). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-10.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10SZ.
      * 1985 VI.6.3.1.1.2 p2: the size of an operand is its number of
      * standard data format characters; a numeric integer DISPLAY
      * item compared with a nonnumeric one is compared as an
      * alphanumeric item of that size (shorter extended by spaces).
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ND       PIC 999 VALUE 12.
       01  A4       PIC X(4) VALUE "012 ".
       01  A2       PIC XX   VALUE "12".
       01  A3       PIC X(3) VALUE "012".
       PROCEDURE DIVISION.
       P0.
           IF ND = A4 DISPLAY "Z1 T" ELSE DISPLAY "Z1 F".
           IF ND = A2 DISPLAY "Z2 T" ELSE DISPLAY "Z2 F".
           IF ND = A3 DISPLAY "Z3 T" ELSE DISPLAY "Z3 F".
           IF ND > A2 DISPLAY "Z4 T" ELSE DISPLAY "Z4 F".
           IF ND = "012" DISPLAY "Z5 T" ELSE DISPLAY "Z5 F".
           EXIT PROGRAM.
       END PROGRAM S10SZ.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_1_3-2
      *> rules: [1985-GR-VI.6.3.1.1.3-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.1.1.3 GR2 (Relation Condition). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  NUM PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 3.
           IF IX = 3
               DISPLAY "LIT EQUAL"
           ELSE
               DISPLAY "LIT NOT EQUAL".
           IF IX = NUM
               DISPLAY "ITEM EQUAL"
           ELSE
               DISPLAY "ITEM NOT EQUAL".
           IF IX < 4
               DISPLAY "LESS 4"
           ELSE
               DISPLAY "NOT LESS 4".
           IF IX > 2
               DISPLAY "GREATER 2"
           ELSE
               DISPLAY "NOT GREATER 2".
           EXIT PROGRAM.
       END PROGRAM RELIDX.
      *>--- test
      *> id: 1985-SR-VI_6_3_1_1_2-3
      *> rules: [1985-SR-VI.6.3.1.1.2-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.1.1.2 SR3 (Relation Condition). A refusal: the
      *> rule forbids line 11 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2532 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCOND.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NUM-A    PIC 9V9 VALUE 1.5.
       01  ALF-B    PIC XX VALUE "15".
       01  NUM-I    PIC 99 VALUE 15.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NUM-A = ALF-B
               DISPLAY "EQUAL"
           END-IF.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_3_1_1_3-p1
      *> rules: [1985-SR-VI.6.3.1.1.3-p1]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.1.1.3 p1 (Relation Condition). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2533 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-10.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10I.
      * VI.6.3.1.1.3: index data item vs numeric literal is not a listed pair
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE   PIC 9 OCCURS 5 TIMES INDEXED BY IX IY.
       01  XD       USAGE INDEX.
       01  YD       USAGE INDEX.
       01  N3       PIC 9(3) VALUE 3.
       PROCEDURE DIVISION.
       P0.
           SET IX TO 3. SET IY TO 3. SET XD TO IX. SET YD TO IX.
           IF XD = 3 DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
