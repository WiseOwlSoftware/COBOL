      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1470_relation_of_two_literals_runs
      *> rules: [GR-8.8.4.2.1-13, 1985-GR-VI.6.3.1.1.2-L2.1, 1985-GR-VI.6.3.1.1.2-L2.2]
      *> accept: [85]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1470G1.
      *> ISO 8.8.4.2.1 - "A relation condition shall contain at least
      *> one reference to an operand that is not a literal."  The
      *> sentence is neither a general format nor a syntax rule, so
      *> ISO 4.2.2 asks the warning mechanism to indicate it: "This
      *> warning mechanism shall indicate violations of such rules."
      *> Each relation below compares two literals, draws warning
      *> COBOL3146, and still COMPILES and RUNS, its value the one
      *> the 8.8.4.2 comparison rules give (docs/CONFORMANCE.md
      *> D-RELLITERAL; kb/Work PB1470).  A figurative constant is a
      *> literal (8.3.3.6 is a clause of 8.3.3 Literals), and so is a
      *> symbolic-character, "a user-defined figurative constant"
      *> (8.3.2.2.29).
      *>
      *> T01  1 = 1                     true
      *> T02  1 < 2                     true
      *> T03  "A" = SPACE               false: SPACE is one space here
      *> T04  ZERO = ZERO               true
      *> T05  "AB" = "AB "              true: the shorter operand is
      *>                                padded with spaces (8.8.4.2.7
      *>                                rule 2)
      *> T06  SB = "B"                  true: SB IS 67, the 67th
      *>                                character of the native set
      *> T07  1 = N OR 2  (N = 1)       true: 1 = N holds
      *> T08  1 = N OR 2  (N = 3)       false: neither 1 = 3 nor the
      *>                                abbreviated 1 = 2 (8.8.4.12)
      *> T09  PERFORM UNTIL 1 = 1       14.9.28.4 GR10: "If the
      *>                                condition is true when the
      *>                                PERFORM statement is entered,
      *>                                and the TEST BEFORE phrase is
      *>                                specified or implied, no
      *>                                transfer to the specified set
      *>                                of statements takes place":
      *>                                C stays 0
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SB IS 67.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 C PIC 9 VALUE 0.
       01  C-E PIC X.
       PROCEDURE DIVISION.
       P0.
           IF 1 = 1 DISPLAY "T01 Y" ELSE DISPLAY "T01 N" END-IF.
           IF 1 < 2 DISPLAY "T02 Y" ELSE DISPLAY "T02 N" END-IF.
           IF "A" = SPACE DISPLAY "T03 Y" ELSE DISPLAY "T03 N" END-IF.
           IF ZERO = ZERO DISPLAY "T04 Y" ELSE DISPLAY "T04 N" END-IF.
           IF "AB" = "AB " DISPLAY "T05 Y" ELSE DISPLAY "T05 N"
           END-IF.
           IF SB = "B" DISPLAY "T06 Y" ELSE DISPLAY "T06 N" END-IF.
           IF 1 = N OR 2 DISPLAY "T07 Y" ELSE DISPLAY "T07 N" END-IF.
           MOVE 3 TO N.
           IF 1 = N OR 2 DISPLAY "T08 Y" ELSE DISPLAY "T08 N" END-IF.
           PERFORM UNTIL 1 = 1
               ADD 1 TO C
           END-PERFORM.
           MOVE C TO C-E
           DISPLAY "T09 " C-E.
           EXIT PROGRAM.
       END PROGRAM PB1470G1.
      *>--- test
      *> id: l1c32_relation_alphabetic_alphanumeric
      *> rules: [GR-8.8.4.2.1-2, GR-8.8.4.2.1-3, GR-8.8.4.2.1-7]
      *> accept: [85]
      *>---
      *> ISO §2023:8.8.4.2.1 2) 3) 7) — relations between alphabetic and alphanumeric operands
      *>
      *> THE RULES. §2023:8.8.4.2.1: "Comparisons are defined for the following:"
      *>   2) "Two operands of class alphabetic."
      *>   3) "Two operands of class alphanumeric."
      *>   7) "Two operands of different classes where each operand is from the set of
      *>      classes alphanumeric, alphabetic, or national."
      *> and, same clause: "For comparison, an alphanumeric group item shall be treated as
      *> an elementary alphanumeric data item. A class alphabetic operand shall be treated
      *> as though it were an operand of class alphanumeric."
      *> The comparison itself is §2023:8.8.4.2.7 (standard comparison; no PROGRAM COLLATING
      *> SEQUENCE is declared, and only SPACE and the letters A-D are compared, which are
      *> ordered SPACE < A < B < C < D in the native sequence):
      *>   1) equal length: "The operand that contains the character that is positioned
      *>      higher in the alphanumeric collating sequence is the greater operand."
      *>   2) unequal length: "comparison proceeds as though the shorter operand were
      *>      extended on the right by sufficient alphanumeric spaces".
      *> The NOTE of §2023:8.8.4.2.1: "All comparisons involving numeric-edited data items are
      *> alphanumeric or national comparisons".
      *>
      *> cite.py (NOTE PB1554: cite.py labels the unnumbered group/alphabetic sentence of
      *> §2023:8.8.4.2.1 as list item "13)"; it is the paragraph after item 13):
      *>   OK  §2023:8.8.4.2.1 GR2  (General)
      *>   OK  §2023:8.8.4.2.1 GR3  (General)
      *>   OK  §2023:8.8.4.2.1 GR7  (General)
      *>   OK  §2023:8.8.4.2.1 GR13  (General)  [the group/alphabetic sentence]
      *>   OK  §2023:8.8.4.2.7 GR1  (Comparison of alphanumeric operands)
      *>   OK  §2023:8.8.4.2.7 GR2  (Comparison of alphanumeric operands)
      *>
      *> DERIVATION of every expected line (T = condition true, F = false):
      *>  item 2 (alphabetic vs alphabetic)
      *>   R2-1 A3 "ABC" = A5 "ABC  ": A3 extended to "ABC  ", all equal -> T
      *>   R2-2 A3 "ABC" < A5B "ABC A": "ABC  " vs "ABC A", 5th SPACE < A -> T
      *>   R2-3 A3 > A5: they are equal -> F
      *>   R2-4 A3 < A3D "ABD": 3rd C < D -> T
      *>  item 3 (alphanumeric vs alphanumeric, incl. group and numeric-edited)
      *>   R3-1 X3 "ABC" = X5 "ABC  " -> T (space extension)
      *>   R3-2 X5 "ABC  " < X4 "ABCA": X4 extended "ABCA ", 4th SPACE < A -> T
      *>   R3-3 group G1 ("AB" + 9(2) 12) = "AB12" -> T (group is elementary X(4))
      *>   R3-4 G1 "AB12" > "AB1": "AB1" extended "AB1 ", 4th 2 > SPACE -> T
      *>   R3-5 group G2 (9(3) 5 = "005") = "005" -> T
      *>   R3-6 G2 = "5": "005" vs "5  " -> F (alphanumeric, NOT algebraic)
      *>   R3-7 NE ZZ9 after MOVE 12 = " 12" -> T
      *>   R3-8 NE " 12" = "12": "12 " -> F (character compare, not numeric)
      *>  item 7 (alphabetic vs alphanumeric, the 1985 members of the set)
      *>   R7-1 A3 "ABC" = X5 "ABC  " -> T
      *>   R7-2 A3 "ABC" < X4 "ABCA": "ABC " vs "ABCA" -> T
      *>   R7-3 X2 "AB" < A3 "ABC": "AB " vs "ABC", SPACE < C -> T
      *>   R7-4 A5 "ABC  " = literal "ABC" -> T
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C32A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A3           PIC A(3) VALUE "ABC".
       01 A3D          PIC A(3) VALUE "ABD".
       01 A5           PIC A(5) VALUE "ABC".
       01 A5B          PIC A(5) VALUE "ABC A".
       01 X2           PIC X(2) VALUE "AB".
       01 X3           PIC X(3) VALUE "ABC".
       01 X4           PIC X(4) VALUE "ABCA".
       01 X5           PIC X(5) VALUE "ABC".
       01 G1.
          05 G1-A      PIC X(2) VALUE "AB".
          05 G1-N      PIC 9(2) VALUE 12.
       01 G2.
          05 G2-N      PIC 9(3) VALUE 5.
       01 NE           PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 12 TO NE.
           IF A3 = A5 DISPLAY "R2-1 T" ELSE DISPLAY "R2-1 F".
           IF A3 < A5B DISPLAY "R2-2 T" ELSE DISPLAY "R2-2 F".
           IF A3 > A5 DISPLAY "R2-3 T" ELSE DISPLAY "R2-3 F".
           IF A3 < A3D DISPLAY "R2-4 T" ELSE DISPLAY "R2-4 F".
           IF X3 = X5 DISPLAY "R3-1 T" ELSE DISPLAY "R3-1 F".
           IF X5 < X4 DISPLAY "R3-2 T" ELSE DISPLAY "R3-2 F".
           IF G1 = "AB12" DISPLAY "R3-3 T" ELSE DISPLAY "R3-3 F".
           IF G1 > "AB1" DISPLAY "R3-4 T" ELSE DISPLAY "R3-4 F".
           IF G2 = "005" DISPLAY "R3-5 T" ELSE DISPLAY "R3-5 F".
           IF G2 = "5" DISPLAY "R3-6 T" ELSE DISPLAY "R3-6 F".
           IF NE = " 12" DISPLAY "R3-7 T" ELSE DISPLAY "R3-7 F".
           IF NE = "12" DISPLAY "R3-8 T" ELSE DISPLAY "R3-8 F".
           IF A3 = X5 DISPLAY "R7-1 T" ELSE DISPLAY "R7-1 F".
           IF A3 < X4 DISPLAY "R7-2 T" ELSE DISPLAY "R7-2 F".
           IF X2 < A3 DISPLAY "R7-3 T" ELSE DISPLAY "R7-3 F".
           IF A5 = "ABC" DISPLAY "R7-4 T" ELSE DISPLAY "R7-4 F".
           EXIT PROGRAM.
       END PROGRAM L1C32A.
      *>--- test
      *> id: pb3691_relation_function_operands
      *> rules: [GR-8.8.4.2.1-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3691 - THE POSITIVE CONTROL for the pb3691-* refusals: a
      *> refusal's failure mode is reaching source the rule ADMITS, so each
      *> function relation 8.8.4.2.1 DOES define is written here.
      *>
      *> ISO 8.8.4.2.5: "The numeric integer operand shall be an integer
      *> literal or an integer numeric data item of usage display or
      *> national. The other operand may be a literal or data item of class
      *> alphanumeric or national." A function-identifier is a data item
      *> (8.4.3.2.1), so an ALPHANUMERIC function (15.2 1): "an implicit
      *> usage display") is the "other operand", and a numeric or integer
      *> function against a NUMERIC operand is item 1 (8.8.4.2.4: numeric
      *> operands compare by algebraic value), which 8.8.4.2.5 never reaches.
      *>
      *> 01 FUNCTION INTEGER(N) = 7     item 1: 7 = 7                    EQ
      *> 02 FUNCTION INTEGER(N) = N     item 1                           EQ
      *> 03 FUNCTION LENGTH(N) = 4      item 1: N PIC 9(4) is 4 positions EQ
      *> 04 FUNCTION MAX(N 3) < 8       item 1: MAX(7 3) = 7, 7 < 8      LT
      *> 05 FUNCTION UPPER-CASE(S) = "ABCD"  both alphanumeric           EQ
      *> 06 X = FUNCTION UPPER-CASE(X)  "0007" has no letters to change  EQ
      *> 07 N = FUNCTION UPPER-CASE(X)  item 6: the integer display item N
      *>    is moved to an alphanumeric item of 4 positions, "0007"      EQ
      *> 08 N = "0007"                  item 6, the contrast the refusals
      *>    break: the usage display item answers                        EQ
      *> 09 FUNCTION INTEGER(N) NOT = 8 item 1: 7 is not 8               NOT-EQ
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3691-FN-OPERANDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 X PIC X(4) VALUE "0007".
       01 S PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION INTEGER(N) = 7
               DISPLAY "01 EQ" ELSE DISPLAY "01 NE" END-IF
           IF FUNCTION INTEGER(N) = N
               DISPLAY "02 EQ" ELSE DISPLAY "02 NE" END-IF
           IF FUNCTION LENGTH(N) = 4
               DISPLAY "03 EQ" ELSE DISPLAY "03 NE" END-IF
           IF FUNCTION MAX(N 3) < 8
               DISPLAY "04 LT" ELSE DISPLAY "04 GE" END-IF
           IF FUNCTION UPPER-CASE(S) = "ABCD"
               DISPLAY "05 EQ" ELSE DISPLAY "05 NE" END-IF
           IF X = FUNCTION UPPER-CASE(X)
               DISPLAY "06 EQ" ELSE DISPLAY "06 NE" END-IF
           IF N = FUNCTION UPPER-CASE(X)
               DISPLAY "07 EQ" ELSE DISPLAY "07 NE" END-IF
           IF N = "0007"
               DISPLAY "08 EQ" ELSE DISPLAY "08 NE" END-IF
           IF FUNCTION INTEGER(N) NOT = 8
               DISPLAY "09 NOT-EQ" ELSE DISPLAY "09 EQ" END-IF
           EXIT PROGRAM.
       END PROGRAM PB3691-FN-OPERANDS.
      *>--- test
      *> id: pb5106-numeric-with-group-1985
      *> rules: [GR-8.8.4.2.1-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> A numeric operand compared with a GROUP operand.
      *>
      *> 1985 6.3.1.1.2 GR2 (python scripts/spec/cite.py --check
      *> "§1985:VI.6.3.1.1.2 GR2" "moved to a group item of the same
      *> size"): "If the nonnumeric operand is a group item, the numeric
      *> operand is treated as though it were moved to a group item of
      *> the same size as the numeric data item ..., and the content of
      *> this group item were then compared to the nonnumeric operand."
      *> A move to a group has no conversion (§1985:VI.6.19.4 GR3 item
      *> 5), so a SEPARATE sign character, part of the item, is
      *> compared: SN = -5 is the three characters "-05" and ST = -5 is
      *> "05-".
      *>
      *> From 2002 (§2002:8.8.4.1.1) a group is treated as an
      *> elementary alphanumeric item, so the numeric operand is moved
      *> by the elementary rule, which drops the sign
      *> (§2023:14.9.25.4 GR6a): SN is "05", and "05" is compared
      *> with "-05" after the shorter is padded with a space.
      *>
      *> Why each leg can fail: U1 and U2 are the unsigned control; U3
      *> and U5 (a group as subject or object) and U6 (SIGN TRAILING)
      *> are true only when the sign character is compared at 85, false
      *> elsewhere; U4 is the reverse.  U7 is the EVALUATE range, which
      *> lowers to the same relation pair (§2023:14.7.8): the group ends
      *> LO and HI hold "-05", so SN is within them only at 85. U7
      *> witnesses the relation pair only: the range-membership node
      *> (IN alphabet-name, EC-RANGE-INVALID checking) is a 2002 route
      *> that --std 85 refuses (kb/Work PB5133).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5106-NUM-GROUP.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1  PIC X VALUE "0".
           05  G2  PIC X VALUE "5".
       01  N   PIC 99 VALUE 5.
       01  SN  PIC S99 SIGN IS LEADING SEPARATE CHARACTER
               VALUE -5.
       01  ST  PIC S99 SIGN IS TRAILING SEPARATE CHARACTER
               VALUE -5.
       01  H.
           05  H1  PIC X(3) VALUE "-05".
       01  H2.
           05  H21 PIC X(3) VALUE "-05".
       01  LO.
           05  LO1 PIC X(3) VALUE "-05".
       01  HI.
           05  HI1 PIC X(3) VALUE "-05".
       01  T.
           05  T1  PIC X(3) VALUE "05-".
       PROCEDURE DIVISION.
       P1.
           IF N = G DISPLAY "U1 EQUAL" ELSE DISPLAY "U1 NOT EQUAL".
           MOVE " 5" TO G.
           IF N = G DISPLAY "U2 EQUAL" ELSE DISPLAY "U2 NOT EQUAL".
           IF SN = H DISPLAY "U3 EQUAL" ELSE DISPLAY "U3 NOT EQUAL".
           MOVE "05" TO H.
           IF SN = H DISPLAY "U4 EQUAL" ELSE DISPLAY "U4 NOT EQUAL".
           IF H2 = SN DISPLAY "U5 EQUAL" ELSE DISPLAY "U5 NOT EQUAL".
           IF ST = T DISPLAY "U6 EQUAL" ELSE DISPLAY "U6 NOT EQUAL".
           EVALUATE SN
               WHEN LO THRU HI DISPLAY "U7 IN"
               WHEN OTHER DISPLAY "U7 OUT"
           END-EVALUATE.
           EXIT PROGRAM.
       END PROGRAM PB5106-NUM-GROUP.
      *>--- test
      *> id: pb5132-numeric-embedded-sign-with-group-1985
      *> rules: [GR-8.8.4.2.1-6]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5132 item 4 - a signed numeric item with an EMBEDDED
      *> (overpunched) sign opposite a GROUP; pb5106-numeric-with-group-
      *> 1985 pins the SEPARATE-sign items.
      *>
      *> 1985 6.3.1.1.2 GR2 (python scripts/spec/cite.py --check
      *> "§1985:VI.6.3.1.1.2 GR2" "moved to a group item of the same
      *> size"): "If the nonnumeric operand is a group item, the numeric
      *> operand is treated as though it were moved to a group item of
      *> the same size as the numeric data item ..., and the content of
      *> this group item were then compared to the nonnumeric operand."
      *> A move to a group has no conversion (§1985:VI.6.19.4 GR3 item
      *> 5), so the group holds the numeric item's own storage, the
      *> overpunched sign included. GS and GL below REDEFINE SE and SL,
      *> so they hold exactly those bytes and the comparison is EQUAL
      *> at 85 whatever representation the implementor gives the
      *> embedded sign.
      *>
      *> From 2002 (§2002:8.8.4.1.1) a group is treated as an
      *> elementary alphanumeric item, so the numeric operand is moved
      *> by the elementary rule, which drops the sign
      *> (§2023:14.9.25.4 GR6a): -5 becomes "05". The group still holds
      *> the overpunched bytes, whose last or first character is the
      *> digit with the negative sign carried in it, not the plain digit
      *> "5", so the comparison is NOT EQUAL.
      *>
      *> Why each leg can fail: E1 is a trailing embedded sign with the
      *> group as the object, E2 a leading embedded sign with the group
      *> as the subject; each is true only when the item's own bytes are
      *> compared (85). E3 is the unsigned control: P holds 5 and its
      *> redefining group PG holds the same bytes, EQUAL at every
      *> edition, so the difference above comes from the sign alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5132-EMB-GROUP.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SE  PIC S99 VALUE -5.
       01  GS REDEFINES SE.
           05  GS1 PIC XX.
       01  SL  PIC S99 SIGN IS LEADING VALUE -5.
       01  GL REDEFINES SL.
           05  GL1 PIC XX.
       01  P   PIC 99 VALUE 5.
       01  PG REDEFINES P.
           05  PG1 PIC XX.
       PROCEDURE DIVISION.
       P1.
           IF SE = GS DISPLAY "E1 EQUAL" ELSE DISPLAY "E1 NOT EQUAL".
           IF GL = SL DISPLAY "E2 EQUAL" ELSE DISPLAY "E2 NOT EQUAL".
           IF P = PG DISPLAY "E3 EQUAL" ELSE DISPLAY "E3 NOT EQUAL".
           EXIT PROGRAM.
       END PROGRAM PB5132-EMB-GROUP.
