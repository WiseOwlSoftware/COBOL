      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_6_19_4-1
      *> rules: [1985-GR-VI.6.19.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.19.4 GR1 (THE MOVE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC.
           05  A    PIC X(3) VALUE "ABC".
           05  B    PIC 9(3) VALUE 123.
           05  C    PIC X(2) VALUE "ZZ".
       01  DST.
           05  B    PIC 9(5) VALUE 0.
           05  D    PIC X(2) VALUE "QQ".
           05  A    PIC X(3) VALUE SPACES.
       01  B-E1 PIC ZZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE CORRESPONDING SRC TO DST.
           DISPLAY A OF DST.
           MOVE B OF DST TO B-E1
           DISPLAY B-E1.
           DISPLAY D OF DST.
           EXIT PROGRAM.
       END PROGRAM MOVCORR.
      *>--- test
      *> id: pb5185_move_corresponding_subscript_per_pair
      *> rules: [1985-GR-VI.6.19.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.19.4 GR1 (THE MOVE STATEMENT): "The results are the same as
      *> if the user had referred to each pair of corresponding identifiers in
      *> separate MOVE statements." Each separate MOVE evaluates its own
      *> subscripts, so a pair that stores into a subscript of a group operand
      *> changes the element the later pairs use. TBL holds A(1,1)=22,
      *> A(1,2)=85, A(2,1)=57, A(2,2)=66, and I OF B and J OF B start at 1.
      *> Pair I stores I OF A(1,1) = 2 into I OF B. Pair J then identifies
      *> A(2,1) and stores its J, 7, into J OF B, so B is "27", the result of
      *> the two separate MOVEs in the order written. A compiler that
      *> identifies A(I OF B, J OF B) once, at the start, prints "22".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5185A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  R OCCURS 2 TIMES.
               10  A OCCURS 2 TIMES.
                   15  I  PIC 9.
                   15  J  PIC 9.
       01  B.
           05  I  PIC 9.
           05  J  PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE "22855766" TO TBL.
           MOVE 1 TO I OF B.
           MOVE 1 TO J OF B.
           MOVE CORRESPONDING A (I OF B, J OF B) TO B.
           DISPLAY B.
           EXIT PROGRAM.
       END PROGRAM PB5185A.
      *>--- test
      *> id: pb5767_move_corresponding_redefined_subscript_per_pair_85
      *> rules: [1985-GR-VI.6.19.4-1, 1985-GR-VI.6.19.4-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5767 - §1985:VI.6.19.4 GR1: "The results are the same as
      *> if the user had referred to each pair of corresponding identifiers
      *> in separate MOVE statements"; GR2: "Any length evaluation or
      *> subscripting associated with identifier-2 is evaluated immediately
      *> before the data is moved to the respective data item". So each pair
      *> evaluates the group operands' subscripts afresh, also when a
      *> subscript's data-name lies in a REDEFINED record (whose read is a
      *> statement-level temporary in this compiler: the defect stored it
      *> once, before the first pair, and every pair read it).
      *> Why each leg can fail:
      *>   SEND  T = "22111911", I OF R = J OF R = 1, R redefined by RX:
      *>         MOVE CORRESPONDING S (I OF R, J OF R) TO R. Pair I moves
      *>         I OF S (1, 1) = 2 to I OF R; pair J then reads S (2, 1),
      *>         J = 9: R is "29", the separate MOVEs in declaration order.
      *>         Frozen (the defect) it read S (1, 1) again: "22".
      *>   RECV  the subscripts KA, KB lie in TX, which redefines T itself:
      *>         MOVE CORRESPONDING SRC TO S (KA, KB) with SRC = K 2, L 2
      *>         and T = "11111111". Pair K stores 2 into K OF S (1, 1),
      *>         which is KA, so pair L stores into S (2, 1): "21111211".
      *>         Frozen (the defect): "22111111".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5767MC85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 I PIC 9.
          05 J PIC 9.
       01 RX REDEFINES R PIC X(2).
       01 T.
          05 RW OCCURS 2.
             10 S OCCURS 2.
                15 I PIC 9.
                15 J PIC 9.
       01 SRC.
          05 K PIC 9 VALUE 2.
          05 L PIC 9 VALUE 2.
       01 U.
          05 UW OCCURS 2.
             10 US OCCURS 2.
                15 K PIC 9.
                15 L PIC 9.
       01 UX REDEFINES U.
          05 KA PIC 9.
          05 KB PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE "22111911" TO T.
           MOVE 1 TO I OF R. MOVE 1 TO J OF R.
           MOVE CORRESPONDING S (I OF R, J OF R) TO R.
           DISPLAY "SEND " RX.
           MOVE "11111111" TO U.
           MOVE CORRESPONDING SRC TO US (KA, KB).
           DISPLAY "RECV " U.
           EXIT PROGRAM.
       END PROGRAM PB5767MC85.
      *>--- test
      *> id: g85_bf05_02
      *> rules: [1985-GR-VI.6.19.4-2]
      *> accept: [85]
      *>---
      * §1985:VI.6.19.4 GR2 - one sender, several receivers:
      * R1 "MOVE a (b) TO b, c (b)" with A = 2 5 7, B = 1: temp = A (1)
      *    = 2, B = 2, then C (B) = C (2) = 2, so C-TBL = 020. A sender
      *    subscript re-evaluated per receiver gives 050; a receiver
      *    subscript evaluated before the statement gives 200.
      * R2 a reference-modified sender X (N:1) "is evaluated only once,
      *    immediately before data is moved to the first of the
      *    receiving operands": N = 1 so temp = "3", N becomes 3 and Y
      *    receives "3", not X (3:1) = "5".
      * R3 the length of a sender X (1:N) is evaluated once: N = 2 so
      *    temp = "34"; N (PIC 9) receives the integer 34 truncated to
      *    4; Y2 receives "34" padded, not "3456".
      * R4 the length of a receiver W (1:N) is evaluated "immediately
      *    before the data is moved to the respective data item": N
      *    becomes 2, then W (1:2) receives "2" padded, so W = "2 cd",
      *    not "2  d" (N = 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0502.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-TBL.
           02  A           PIC 9 OCCURS 3 TIMES.
       01  C-TBL.
           02  C           PIC 9 OCCURS 3 TIMES.
       01  B               PIC 9.
       01  N               PIC 9.
       01  X               PIC X(4) VALUE "3456".
       01  Y               PIC X.
       01  Y2              PIC X(4).
       01  W               PIC X(4).
       01  B-E PIC X.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE 2 TO A (1).
           MOVE 5 TO A (2).
           MOVE 7 TO A (3).
           MOVE ZERO TO C-TBL.
           MOVE 1 TO B.
           MOVE A (B) TO B, C (B).
           MOVE B TO B-E
           DISPLAY "R1=" B-E " " C-TBL.
           MOVE 1 TO N.
           MOVE X (N:1) TO N, Y.
           MOVE N TO N-E
           DISPLAY "R2=" N-E " " Y.
           MOVE 2 TO N.
           MOVE X (1:N) TO N, Y2.
           MOVE N TO N-E
           DISPLAY "R3=" N-E " [" Y2 "]".
           MOVE 3 TO N.
           MOVE "abcd" TO W.
           MOVE "2" TO N, W (1:N).
           MOVE N TO N-E
           DISPLAY "R4=" N-E " [" W "]".
           EXIT PROGRAM.
       END PROGRAM G85BF0502.
      *>--- test
      *> id: 1985-GR-VI_6_19_4-3
      *> rules: [1985-GR-VI.6.19.4-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.19.4 GR3 (THE MOVE STATEMENT). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0819 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVET.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NUM-ITEM PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACE TO NUM-ITEM.
           DISPLAY NUM-ITEM.
           STOP RUN.
      *>--- test
      *> id: pb5677_figurative_digit_to_noninteger_85
      *> rules: [1985-GR-VI.6.19.4-3, 1985-GR-VI.6.19.4-4]
      *> accept: [85]
      *>---
      *> kb/Work PB6904: portable. NP is declared PACKED-DECIMAL, the
      *> packed usage the 1985 USAGE format lists (§1985:VI.5.14.2: BINARY,
      *> COMPUTATIONAL, COMP, DISPLAY, INDEX, PACKED-DECIMAL), where it was
      *> declared COMP-3, which that format does not list; the value NP
      *> holds is the same (§1985:VI.5.14.4 GR9: "Each implementor
      *> specifies the precise effect of the USAGE IS PACKED-DECIMAL clause
      *> upon the alignment and representation"), shown through NP-E.
      *> kb/Work PB5677 - MOVE LOW-VALUE to a noninteger numeric and a
      *> numeric-edited item, where the PROGRAM COLLATING SEQUENCE makes
      *> LOW-VALUE the digit 5 (ALPHABET ALF5 IS "5": "5" is the
      *> character of the lowest ordinal position). The rules, each
      *> checked with cite.py:
      *> - §1985:VI.6.19.4 GR3: "All other figurative constants belong
      *>   to the category alphanumeric" (all but ZERO and SPACE).
      *> - §1985:IV.4.2.2.2.3: the figurative's string "is repeated
      *>   character by character on the right until the size of the
      *>   resultant string is greater than or equal to the number of
      *>   character positions in the associated data item".
      *> - §1985:VI.6.19.4 GR4b.3: "data is moved as if the sending
      *>   operand were described as an unsigned numeric integer", and
      *>   GR4b: "alignment by decimal point and any necessary zero
      *>   filling takes place".
      *> So the sender is the unsigned integer whose digits are as many
      *> 5s as the receiver has character positions, aligned by decimal
      *> point: the fraction digits are zero, the high-order integer
      *> digits truncate. EXPECTED, line by line:
      *>  NV PIC 9(3)V99 (5 positions): 55555 is 55555.00, stored 555.00,
      *>   shown through the REDEFINES as 55500 (never 55555).
      *>  NE PIC ZZ9.99 (6 positions): 555555 edited: 555.00 (never the
      *>   image 555555 with its decimal point overwritten).
      *>  NEB PIC $$9.99 (6 positions): two integer digits: $55.00.
      *>  NS PIC S9(3)V99 SIGN TRAILING SEPARATE (6 positions): the
      *>   sender is unsigned, so the sign is positive (GR4b1): 55500+.
      *>  NI PIC 9(3) (3 positions): 555, the integer receiver.
      *>  NP PIC 9(3)V99 COMP-3 and NB PIC 9(3)V99 COMP: the same value,
      *>   555.00, in their own representations.
      *>  LIT: the nonnumeric literal "55555" into NV and "555555" into
      *>   NE move by the same GR4b3: the same 55500 and 555.00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5677D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. G2HOST
           PROGRAM COLLATING SEQUENCE IS ALF5.
       SPECIAL-NAMES.
           ALPHABET ALF5 IS "5".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NV   PIC 9(3)V99.
       01 X5 REDEFINES NV PIC X(5).
       01 NE   PIC ZZ9.99.
       01 NEB  PIC $$9.99.
       01 NS   PIC S9(3)V99 SIGN TRAILING SEPARATE.
       01 XS REDEFINES NS PIC X(6).
       01 NI   PIC 9(3).
       01 NP   PIC 9(3)V99 PACKED-DECIMAL.
       01 NB   PIC 9(3)V99 COMP.
       01  NI-E PIC ZZ9.
       01  NP-E PIC ZZ9.99.
       01  NB-E PIC ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE LOW-VALUE TO NV NE NEB NS NI NP NB.
           DISPLAY "NV=" X5 " NE=[" NE "] NEB=[" NEB "]".
           MOVE NI TO NI-E
           MOVE NP TO NP-E
           MOVE NB TO NB-E
           DISPLAY "NS=" XS " NI=" NI-E " NP=" NP-E " NB=" NB-E.
           MOVE ZERO TO NV NE.
           MOVE "55555" TO NV.
           MOVE "555555" TO NE.
           DISPLAY "LIT NV=" X5 " NE=[" NE "]".
           EXIT PROGRAM.
       END PROGRAM P5677D.
      *>--- test
      *> id: 1985-GR-VI_6_19_4-4
      *> rules: [1985-GR-VI.6.19.4-4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.19.4 GR4 (THE MOVE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVGR4.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S-NUM    PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER
                    VALUE -123.
       01  A-RCV    PIC X(5).
       01  U-RCV    PIC 9(3).
       01  N-RCV    PIC 9(3).
       01  A-SND    PIC X(2) VALUE "12".
       01  U-RCV-E PIC ZZ9.
       01  N-RCV-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE S-NUM TO A-RCV.
           DISPLAY "[" A-RCV "]".
           MOVE S-NUM TO U-RCV.
           MOVE U-RCV TO U-RCV-E
           DISPLAY U-RCV-E.
           MOVE A-SND TO N-RCV.
           MOVE N-RCV TO N-RCV-E
           DISPLAY N-RCV-E.
           EXIT PROGRAM.
       END PROGRAM MOVGR4.
      *>--- test
      *> id: 1985-GR-VI_6_19_4-4-all-literal
      *> rules: [1985-GR-VI.6.19.4-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5176. §1985:IV.4.2.2.2.3: a figurative constant
      *> associated with a data item is repeated "character by character
      *> on the right until the size of the resultant string is greater
      *> than or equal to the number of character positions in the
      *> associated data item", and §1985:VI.6.19.4 GR3 puts it in
      *> category alphanumeric, so "data is moved as if the sending
      *> operand were described as an unsigned numeric integer"
      *> (§1985:VI.6.19.4 GR4), aligned by decimal point with any
      *> necessary zero filling and then edited (§1985:VI.6.19.4 GR4
      *> b). Expected, by the rules, the integer of the repeated string
      *> and the receiver's own alignment and editing:
      *>   ALL "5"  to 9(3)V99 (5 positions): 55555    -> 555.00
      *>   ALL "12" to 9(3)V99:               12121    -> 121.00
      *>   ALL "5"  to ZZ9.99 (6 positions):  555555   -> 555.00
      *>   ALL "12" to 9(3).99 (6 positions): 121212   -> 212.00
      *>   ALL "12" to S9(3) SIGN LEADING SEPARATE (4 positions, the
      *>            sign is one): 1212 -> the three low-order digits,
      *>            +212, which moved to PIC X(3) is 212 (the sign is
      *>            not moved, §1985:VI.6.19.4 GR4a
      *> A compiler that fills the digit positions of the noninteger
      *> receiver by position gives 555.55 and 121.21, one that stores
      *> the repeated characters as the edited item's image gives
      *> 555555, and one that counts three positions for the separate
      *> sign item gives +121. The numeric edited receivers are shown
      *> as stored; the numeric ones through an edited item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVALLN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N3V2 PIC 9(3)V99.
       01  NE   PIC ZZ9.99.
       01  NP   PIC 9(3).99.
       01  NSS  PIC S9(3) SIGN LEADING SEPARATE.
       01  SHOW PIC ZZ9.99.
       01  SX   PIC X(3).
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "5" TO N3V2.
           MOVE N3V2 TO SHOW.
           DISPLAY "A [" SHOW "]".
           MOVE ALL "12" TO N3V2.
           MOVE N3V2 TO SHOW.
           DISPLAY "B [" SHOW "]".
           MOVE ALL "5" TO NE.
           DISPLAY "C [" NE "]".
           MOVE ALL "12" TO NP.
           DISPLAY "D [" NP "]".
           MOVE ALL "12" TO NSS.
           MOVE NSS TO SX.
           DISPLAY "E [" SX "]".
           EXIT PROGRAM.
       END PROGRAM MVALLN.
      *>--- test
      *> id: pb5852_move_sign_of_sending_operand
      *> rules: [1985-GR-VI.6.19.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. The test observes the sign of a negative zero ("the sign of the sending operand is
      *> placed in the receiving item", §1985:VI.6.19.4 GR4b.1). The sign position and representation of a signed item
      *> are the implementor's (§1985:VI.5.12.4 GR4), and an edited view of a zero shows the value alone, so no portable
      *> program observes the expected lines.
      *>
      *> kb/Work PB5852 - the sign of a MOVE whose result truncates to
      *> zero. §1985:VI.6.19.4 GR4b.1 (cite.py: OK): "When a signed
      *> numeric item is the receiving item, the sign of the sending
      *> operand is placed in the receiving item", so at 85 a negative
      *> sender whose digits all truncate away stores a NEGATIVE zero.
      *> §2023:14.9.25.4 GR6d.2.a (cite.py: OK): "the sign of the
      *> numeric value shall be represented in the receiving operand",
      *> the value after truncation, zero: at 2023 the zero is positive,
      *> which the twin test 14.9.25-MOVE/
      *> pb5852_move_sign_of_numeric_value_2023 pins. DERIVATION, line by
      *> line (2023's in parentheses):
      *>  LIT->L, S3->L: -100 into S99 SIGN LEADING SEPARATE keeps the
      *>   digits 00 and, at 85, the sender's minus: -00 (2023: +00).
      *>  S3->T: the trailing separate sign: 00- (2023: 00+).
      *>  S3->P: a plain S99 over-punches its last digit (the default
      *>   IBM convention, DOC-A.1-177): negative zero is 0} (2023: 0{),
      *>   shown through the REDEFINES X as characters.
      *>  S1->L: -1 is not truncated: -01 at both editions.
      *>  L->L4: L holds -00; moved on, the SENDING OPERAND is negative,
      *>   so L4 is -00 at 85 (the value is zero: +00 at 2023).
      *>  LOW->L3: -0.4 truncates on the right (GR4b alignment): -00 at
      *>   85, +00 at 2023.
      *>  S3->U: an unsigned receiver takes "the absolute value of the
      *>   sending operand" and no sign (GR4b2): 00 at both.
      *>  POS->L5: a positive sender truncated to zero: +00 at both.
      *>  LIT-0: a literal is its value, "the algebraic quantity
      *>   represented by the characters" (§1985:IV.4.2.2.2.2 GR4,
      *>   cite.py: OK), and zero has no sign to place: +00 at both.
      *>  INIT: INITIALIZE REPLACING moves -100 by "an implicit MOVE
      *>   statement" (§1985:VI.6.17.4 GR2b, cite.py: OK): -00 at 85.
      *>  FILE: a group holding -00 and 00- is written and read back as
      *>   characters (a group move, GR5): -0000- at 85, +0000+ at 2023;
      *>   FILE->L5 moves the read field on: -00 at 85.
      *>  A negative zero's VALUE is zero: "Zero is considered a unique
      *>   value regardless of the sign" (§1985:VI.6.3.1.1.1, cite.py:
      *>   OK), so L = 0 holds; the sign condition calls an operand
      *>   "negative if its value is less than zero" (§1985:VI.6.3.1.5,
      *>   cite.py: OK), so L is ZERO and neither NEGATIVE nor POSITIVE.
      *>  COMPUTE C = L stores "the value of the arithmetic expression"
      *>   (§1985:VI.6.8.4 GR2, cite.py: OK), zero, whose sign is
      *>   positive: +00; ADD 1 TO L adds 1 to zero: +01. Both editions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5852MV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "pb5852.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE.
       01  SREC        PIC X(6).
       WORKING-STORAGE SECTION.
       01  L           PIC S99 SIGN LEADING SEPARATE.
       01  T           PIC S99 SIGN TRAILING SEPARATE.
       01  P           PIC S99.
       01  X REDEFINES P PIC XX.
       01  S3          PIC S999 VALUE -100.
       01  S1          PIC S99 VALUE -1.
       01  L3          PIC S99 SIGN LEADING SEPARATE.
       01  L4          PIC S99 SIGN LEADING SEPARATE.
       01  L5          PIC S99 SIGN LEADING SEPARATE.
       01  U           PIC 99.
       01  G.
           05  G-L     PIC S99 SIGN LEADING SEPARATE.
           05  G-T     PIC S99 SIGN TRAILING SEPARATE.
       01  G2.
           05  G2-L    PIC S99 SIGN LEADING SEPARATE.
           05  G2-T    PIC S99 SIGN TRAILING SEPARATE.
       01  INI.
           05  INI-L   PIC S99 SIGN LEADING SEPARATE.
       01  C           PIC S99 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       P0.
           MOVE -100 TO L.
           DISPLAY "LIT->L  [" L "]".
           MOVE S3 TO L.
           DISPLAY "S3->L   [" L "]".
           MOVE S3 TO T.
           DISPLAY "S3->T   [" T "]".
           MOVE S3 TO P.
           DISPLAY "S3->P   [" X "]".
           MOVE S1 TO L.
           DISPLAY "S1->L   [" L "]".
           MOVE S3 TO L.
           MOVE L TO L4.
           DISPLAY "L->L4   [" L4 "]".
           MOVE -0.4 TO L3.
           DISPLAY "LOW->L3 [" L3 "]".
           MOVE S3 TO U.
           DISPLAY "S3->U   [" U "]".
           MOVE 100 TO L5.
           DISPLAY "POS->L5 [" L5 "]".
           MOVE -0 TO L5.
           DISPLAY "LIT-0   [" L5 "]".
           INITIALIZE INI REPLACING NUMERIC DATA BY -100.
           DISPLAY "INIT    [" INI-L "]".
           MOVE S3 TO G-L G-T.
           OPEN OUTPUT SFILE.
           WRITE SREC FROM G.
           CLOSE SFILE.
           OPEN INPUT SFILE.
           READ SFILE INTO G2 AT END DISPLAY "NO RECORD".
           CLOSE SFILE.
           DISPLAY "FILE    [" G2 "]".
           MOVE G2-L TO L5.
           DISPLAY "FILE->L5[" L5 "]".
           IF L = 0 DISPLAY "L = 0" ELSE DISPLAY "L NOT = 0".
           IF L IS ZERO DISPLAY "L ZERO" ELSE DISPLAY "L NOT ZERO".
           IF L IS NEGATIVE DISPLAY "L NEGATIVE"
               ELSE DISPLAY "L NOT NEGATIVE".
           IF L IS POSITIVE DISPLAY "L POSITIVE"
               ELSE DISPLAY "L NOT POSITIVE".
           COMPUTE C = L.
           DISPLAY "COMPUTE [" C "]".
           ADD 1 TO L.
           DISPLAY "ADD 1   [" L "]".
           EXIT PROGRAM.
       END PROGRAM PB5852MV.
      *>--- test
      *> id: 1985-GR-VI_6_19_4-5
      *> rules: [1985-GR-VI.6.19.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.19.4 GR5 (THE MOVE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. GRPMOVE.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  G1.
000700     05  A1  PIC X(3) VALUE "ABC".
000800     05  B1  PIC 9(2) VALUE 12.
000900 01  G2.
001000     05  C2  PIC 9(2).
001100     05  D2  PIC X(2).
001200 PROCEDURE DIVISION.
001300 P1.
001400     MOVE G1 TO G2.
001500     DISPLAY G2.
001600     DISPLAY D2.
001700     EXIT PROGRAM.
       END PROGRAM GRPMOVE.
      *>--- test
      *> id: g85_f13_04
      *> rules: [1985-GR-VI.6.19.4-6]
      *> accept: [85]
      *>---
      *> §1985:VI.6.19.4 GR6 - Table 1, Legality of Types of MOVE
      *> Statements. Every "Yes" cell is exercised once per receiving
      *> category the cell's column names, and each result is the one
      *> the cell's general rule states (§1985:VI.6.19.4 GR4):
      *>   4a alphanumeric (edited) receiver: standard alignment, space
      *>      fill, the operational sign not moved, no de-editing;
      *>   4b numeric (edited) receiver: decimal-point alignment, zero
      *>      fill, absolute value into an unsigned receiver,
      *>      alphanumeric sent as an unsigned integer, numeric edited
      *>      de-edited;
      *>   4c alphabetic receiver: standard alignment, space fill.
      *> Line prefixes name the cell: A alphabetic, X alphanumeric,
      *> E alphanumeric edited, I numeric integer, N numeric
      *> noninteger, D numeric edited sender. The "No" cells are not
      *> written: a GR states no refusal this case could witness.
      *> The numeric receivers are DISPLAYed through their group items
      *> (G-INT, G-NON), so each line shows the receiver's character
      *> content and no implementor-defined DISPLAY conversion
      *> (§1985:VI.6.10.4 GR1). The alphabetic receiver is DISPLAYed
      *> through its group item G-ALPHA: after the X and E moves it
      *> holds digits and "/", content not compatible with its
      *> alphabetic PICTURE, and a direct reference to such content is
      *> undefined (§1985:VI.6.4.7); the group reference is not.
      *> Why each leg can fail: a refusal of any line rejects a move the
      *> table makes legal; a value other than the derived one breaks
      *> the cell's rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1304.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S-ALPHA PIC A(4) VALUE "ABCD".
       01  S-ALNUM PIC X(4) VALUE "0042".
       01  S-ANED  PIC XX/XX VALUE "12/34".
       01  S-INT   PIC S9(4) VALUE -125.
       01  S-NON   PIC 9(2)V9(3) VALUE 12.345.
       01  S-NED   PIC ZZ9.99.
       01  G-ALPHA.
           05  R-ALPHA PIC A(6).
       01  R-ANED  PIC XXBXXX.
       01  R-ALNUM PIC X(6).
       01  G-INT.
           05  R-INT   PIC 9(4).
       01  G-NON.
           05  R-NON   PIC 9(3)V99.
       01  R-NED   PIC ZZZ9.99.
       PROCEDURE DIVISION.
       P1.
           MOVE S-ALPHA TO R-ALPHA.
           DISPLAY "A-ALPHA [" G-ALPHA "]".
           MOVE S-ALPHA TO R-ANED.
           DISPLAY "A-ANED  [" R-ANED "]".
           MOVE S-ALPHA TO R-ALNUM.
           DISPLAY "A-ALNUM [" R-ALNUM "]".
           MOVE S-ALNUM TO R-ALPHA.
           DISPLAY "X-ALPHA [" G-ALPHA "]".
           MOVE S-ALNUM TO R-ANED.
           DISPLAY "X-ANED  [" R-ANED "]".
           MOVE S-ALNUM TO R-ALNUM.
           DISPLAY "X-ALNUM [" R-ALNUM "]".
           MOVE S-ALNUM TO R-INT.
           DISPLAY "X-INT   [" G-INT "]".
           MOVE S-ALNUM TO R-NON.
           DISPLAY "X-NON   [" G-NON "]".
           MOVE S-ALNUM TO R-NED.
           DISPLAY "X-NED   [" R-NED "]".
           MOVE S-ANED TO R-ALPHA.
           DISPLAY "E-ALPHA [" G-ALPHA "]".
           MOVE S-ANED TO R-ANED.
           DISPLAY "E-ANED  [" R-ANED "]".
           MOVE S-ANED TO R-ALNUM.
           DISPLAY "E-ALNUM [" R-ALNUM "]".
           MOVE S-INT TO R-ANED.
           DISPLAY "I-ANED  [" R-ANED "]".
           MOVE S-INT TO R-ALNUM.
           DISPLAY "I-ALNUM [" R-ALNUM "]".
           MOVE S-INT TO R-INT.
           DISPLAY "I-INT   [" G-INT "]".
           MOVE S-INT TO R-NON.
           DISPLAY "I-NON   [" G-NON "]".
           MOVE S-INT TO R-NED.
           DISPLAY "I-NED   [" R-NED "]".
           MOVE S-NON TO R-INT.
           DISPLAY "N-INT   [" G-INT "]".
           MOVE S-NON TO R-NON.
           DISPLAY "N-NON   [" G-NON "]".
           MOVE S-NON TO R-NED.
           DISPLAY "N-NED   [" R-NED "]".
           MOVE 12.5 TO S-NED.
           MOVE S-NED TO R-ANED.
           DISPLAY "D-ANED  [" R-ANED "]".
           MOVE S-NED TO R-ALNUM.
           DISPLAY "D-ALNUM [" R-ALNUM "]".
           MOVE S-NED TO R-INT.
           DISPLAY "D-INT   [" G-INT "]".
           MOVE S-NED TO R-NON.
           DISPLAY "D-NON   [" G-NON "]".
           MOVE S-NED TO R-NED.
           DISPLAY "D-NED   [" R-NED "]".
           EXIT PROGRAM.
       END PROGRAM G85F1304.
      *>--- test
      *> id: pb6711-move-of-a-switch-mnemonic-name-85
      *> rules: [1985-SR-VI.6.19.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6711 - §1985:VI.6.19.3 SR1: "Literal-1 or the data item referenced by identifier-1
      *> represents the sending area". SW1 is a mnemonic-name SPECIAL-NAMES declares for a switch, never
      *> a data item, so MOVE SW1 TO V is refused, and the refusal says what SW1 is (COBOL1639), not
      *> that no declaration gives the name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6711MS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS S1-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X.
       PROCEDURE DIVISION.
       P0.
           MOVE SW1 TO V.
           STOP RUN.
