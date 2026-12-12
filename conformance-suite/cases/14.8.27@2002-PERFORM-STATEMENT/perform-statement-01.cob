      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2prf20_inline_outofline_set
      *> rules: [2002-GR-14.8.27.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.27.3 GR2 - "An inline PERFORM statement and an
      *>   out-of-line PERFORM statement function identically"; the
      *>   out-of-line set runs "beginning with the first statement of
      *>   procedure-name-1 and ending with the last statement of
      *>   procedure-name-2, or, if procedure-name-2 is not specified,
      *>   the last statement of procedure-name-1"; the inline set is
      *>   "all statements contained within the PERFORM statement".
      *> Each paragraph appends its letter (or the VARYING value) to T
      *>   and P is the next free position; each line shows T(1:P - 1).
      *> DERIVATION of every .out line:
      *>   ONE [A]       PERFORM PA: PA's statements only (no PB).
      *>   THRU [ABC]    PERFORM PA THRU PC: first statement of PA to
      *>                 the last of PC, so PB between them runs too.
      *>   THRU2 [BCBC]  PERFORM PB THRU PC 2 TIMES (GR7): the set
      *>                 PB..PC twice.
      *>   INL2 [BCBC]   the same two statements written inline with
      *>                 2 TIMES: identical to THRU2 (GR2).
      *>   SECT [XY]     PERFORM SX: a section's set is its paragraphs
      *>                 X1 and X2, ending with the last statement of
      *>                 SX - not continuing into PA after it.
      *>   OOLV [123] K=4 and INLV [123] K=4: the same VARYING
      *>                 phrase out-of-line (PV) and inline give the
      *>                 same set executions and the same final K
      *>                 (§2002:14.8.27.3 GR9d.
      *> Each leg fails if a THRU range drops a paragraph in between,
      *>   a basic PERFORM falls through into the next paragraph, a
      *>   section PERFORM runs on past its last paragraph, or the
      *>   inline and out-of-line forms differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRF20.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(12).
       01 P PIC 99.
       01 K PIC 9.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           MOVE SPACES TO T MOVE 1 TO P
           PERFORM PA
           DISPLAY "ONE [" T(1:P - 1) "]"
           MOVE SPACES TO T MOVE 1 TO P
           PERFORM PA THRU PC
           DISPLAY "THRU [" T(1:P - 1) "]"
           MOVE SPACES TO T MOVE 1 TO P
           PERFORM PB THRU PC 2 TIMES
           DISPLAY "THRU2 [" T(1:P - 1) "]"
           MOVE SPACES TO T MOVE 1 TO P
           PERFORM 2 TIMES
               MOVE "B" TO T(P:1)
               ADD 1 TO P
               MOVE "C" TO T(P:1)
               ADD 1 TO P
           END-PERFORM
           DISPLAY "INL2 [" T(1:P - 1) "]"
           MOVE SPACES TO T MOVE 1 TO P
           PERFORM SX
           DISPLAY "SECT [" T(1:P - 1) "]"
           MOVE SPACES TO T MOVE 1 TO P
           PERFORM PV VARYING K FROM 1 BY 1 UNTIL K > 3
           DISPLAY "OOLV [" T(1:P - 1) "] K=" K
           MOVE SPACES TO T MOVE 1 TO P
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3
               MOVE K TO T(P:1)
               ADD 1 TO P
           END-PERFORM
           DISPLAY "INLV [" T(1:P - 1) "] K=" K
           GOBACK.
       PV.
           MOVE K TO T(P:1)
           ADD 1 TO P.
       SX SECTION.
       X1.
           MOVE "X" TO T(P:1)
           ADD 1 TO P.
       X2.
           MOVE "Y" TO T(P:1)
           ADD 1 TO P.
       SA SECTION.
       PA.
           MOVE "A" TO T(P:1)
           ADD 1 TO P.
       PB.
           MOVE "B" TO T(P:1)
           ADD 1 TO P.
       PC.
           MOVE "C" TO T(P:1)
           ADD 1 TO P.
       END PROGRAM G2PRF20.
      *>--- test
      *> id: g2prf21_varying_sequence
      *> rules: [2002-GR-14.8.27.3-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.27.3 GR9 - the VARYING terms and "The sequence of
      *>   operation of the PERFORM statement". Each line is
      *>   <leg> [<values the set saw>] C=<executions> and the final
      *>   induction variable(s). Every BY below that is written as
      *>   omitted takes "For any BY phrase that is omitted, the
      *>   augment value is 1".
      *> DERIVATION of every .out line:
      *>   D1 [12] C=2 J=3   TEST BEFORE, no AFTER (d): J from 1 until
      *>                     J > 2: set at 1, 2; J=3 when condition-1
      *>                     is found true.
      *>   D0 [] C=0 J=5     (a) J is set to 5 BEFORE anything; (d)
      *>                     5 > 2 is true at once: no execution.
      *>   B1 [123] C=3 J=3  TEST AFTER, no AFTER (b): run, test 1>2
      *>                     F, J=2, run, F, J=3, run, test T; J holds
      *>                     its value at the end of the last run.
      *>   B0 [5] C=1 J=5    (b): the set runs once before the first
      *>                     test, even though 5 > 2.
      *>   E [111213212223] A=3 B=1  TEST BEFORE with AFTER (e): B
      *>                     cycles 1..3 inside each A; when B > 3, B
      *>                     is reset to 1 and A augmented; A=3 ends
      *>                     it, leaving A=3, B=1.
      *>   CA [111213212223] A=2 B=3 TEST AFTER with AFTER (c): run,
      *>                     test B >= 3, augment B, ... ; when B >= 3
      *>                     and A >= 2 are both true the statement
      *>                     ends with the values of the last run (c
      *>                     NOTE). c 3 and 4 say "execution proceeds
      *>                     with step a"; read as c step 1 (run the
      *>                     set) - reading it as GR9 a (reset every
      *>                     induction variable) would never end, which
      *>                     c 4's "control is transferred to the end"
      *>                     and the NOTE exclude.
      *>   N [531] C=3 S=-1  BY -2: "the induction variable is actually
      *>                     decremented by the absolute value" (NOTE);
      *>                     S=-1 when S < 1 is found true (d).
      *>   I [147] C=3 I=10  the set adds 2 to I: "all changes to the
      *>                     induction variable ... have immediate
      *>                     effect": 1(+2)+1=4, 4(+2)+1=7, 7(+2)+1=10.
      *>   G [0103071531] G=31  BY STP, the set doubles STP: changes to
      *>                     the augment variable have immediate
      *>                     effect: 1,+2=3,+4=7,+8=15,+16=31 > 20.
      *>   X [0106] X=11     BY BV(N), the set moves 2 to N: identifier-4
      *>                     is identified "each time ... used in a
      *>                     setting or augmenting operation": 1, then
      *>                     +BV(2)=5 -> 6, then +5 -> 11 > 10. Identified
      *>                     once (BV(1)=1) it would give 01..10.
      *> Each leg fails on the wrong test position (D0/B0), the wrong
      *>   final value (any J/A/B/S/I/G/X), a nested-variable order
      *>   error (E/CA), or a cached augment/subscript (G/X).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRF21.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T   PIC X(20).
       01 P   PIC 99.
       01 C   PIC 9.
       01 J   PIC 9.
       01 A   PIC 9.
       01 B   PIC 9.
       01 S   PIC S9.
       01 SE  PIC -9.
       01 I   PIC 99.
       01 G   PIC 99.
       01 STP PIC 99.
       01 X   PIC 99.
       01 N   PIC 9.
       01 BVT VALUE "0105".
          05 BV PIC 99 OCCURS 2.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           PERFORM RST
           PERFORM PJ VARYING J FROM 1 UNTIL J > 2
           DISPLAY "D1 [" T(1:P - 1) "] C=" C " J=" J
           PERFORM RST
           PERFORM PJ VARYING J FROM 5 UNTIL J > 2
           DISPLAY "D0 [] C=" C " J=" J
           PERFORM RST
           PERFORM PJ WITH TEST AFTER VARYING J FROM 1 UNTIL J > 2
           DISPLAY "B1 [" T(1:P - 1) "] C=" C " J=" J
           PERFORM RST
           PERFORM PJ WITH TEST AFTER VARYING J FROM 5 UNTIL J > 2
           DISPLAY "B0 [" T(1:P - 1) "] C=" C " J=" J
           PERFORM RST
           PERFORM PAB VARYING A FROM 1 UNTIL A > 2
                         AFTER B FROM 1 UNTIL B > 3
           DISPLAY "E [" T(1:P - 1) "] A=" A " B=" B
           PERFORM RST
           PERFORM PAB WITH TEST AFTER
                   VARYING A FROM 1 UNTIL A >= 2
                     AFTER B FROM 1 UNTIL B >= 3
           DISPLAY "CA [" T(1:P - 1) "] A=" A " B=" B
           PERFORM RST
           PERFORM VARYING S FROM 5 BY -2 UNTIL S < 1
               MOVE S TO J
               STRING J DELIMITED BY SIZE INTO T WITH POINTER P
               ADD 1 TO C
           END-PERFORM
           MOVE S TO SE
           DISPLAY "N [" T(1:P - 1) "] C=" C " S=" SE
           PERFORM RST
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 9
               MOVE I TO J
               STRING J DELIMITED BY SIZE INTO T WITH POINTER P
               ADD 1 TO C
               ADD 2 TO I
           END-PERFORM
           DISPLAY "I [" T(1:P - 1) "] C=" C " I=" I
           PERFORM RST
           MOVE 1 TO STP
           PERFORM VARYING G FROM 1 BY STP UNTIL G > 20
               STRING G DELIMITED BY SIZE INTO T WITH POINTER P
               MULTIPLY 2 BY STP
           END-PERFORM
           STRING G DELIMITED BY SIZE INTO T WITH POINTER P
           DISPLAY "G [" T(1:P - 1) "] G=" G
           PERFORM RST
           MOVE 1 TO N
           PERFORM VARYING X FROM 1 BY BV(N) UNTIL X > 10
               STRING X DELIMITED BY SIZE INTO T WITH POINTER P
               MOVE 2 TO N
           END-PERFORM
           DISPLAY "X [" T(1:P - 1) "] X=" X
           GOBACK.
       RST.
           MOVE SPACES TO T
           MOVE 1 TO P
           MOVE 0 TO C.
       PJ.
           STRING J DELIMITED BY SIZE INTO T WITH POINTER P
           ADD 1 TO C.
       PAB.
           STRING A B DELIMITED BY SIZE INTO T WITH POINTER P.
       END PROGRAM G2PRF21.
      *>--- test
      *> id: g2prf02_varying_cd_alphanumeric
      *> rules: [2002-SR-14.8.27.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR2 - "Each identifier shall reference a
      *>   numeric elementary item". SQ, the SYMBOLIC QUEUE of the
      *>   input CD, is alphanumeric X(12) (§2002:A.1.2.3 GR2a:
      *>   VARYING SQ is refused at the PERFORM line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRF02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N  PIC 9(4) VALUE 0.
       01 T.
          05 TE PIC X OCCURS 9 INDEXED BY TX.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 IN4    PIC 9(4).
          05 IN9V   PIC 9V9.
          05 FILLER PIC X(69).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING SQ FROM 1 BY 1 UNTIL W-N > 1
               ADD 1 TO W-N
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g2prf03_times_cd_noninteger
      *> rules: [2002-SR-14.8.27.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR2 - "Identifier-1 shall be an integer."
      *>   IN9V 9V9, an item of the record under an input CD
      *>   (§2002:A.1.2.2 SR5), is numeric but not an integer: IN9V
      *>   TIMES is refused at the PERFORM line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRF03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N  PIC 9(4) VALUE 0.
       01 T.
          05 TE PIC X OCCURS 9 INDEXED BY TX.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 IN4    PIC 9(4).
          05 IN9V   PIC 9V9.
          05 FILLER PIC X(69).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM IN9V TIMES
               ADD 1 TO W-N
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g2prf01_cd_operands
      *> rules: [2002-SR-14.8.27.2-2, 2002-SR-14.8.27.2-5, 2002-SR-14.8.27.2-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> PERFORM operands that are communication-section items: the
      *> input CD's TEXT LENGTH TL and MESSAGE COUNT MC (integers of
      *> 4 and 6 digits, §2002:A.1.2.3 GR2 h, k) and the integer items
      *> IN4 9(4), TL1 9, TL2 9 of the record that redefines its area
      *> (§2002:A.1.2.2 SR5; INREC positions 13-18, apart from TL at
      *> 75-78 and MC at 82-87). The facility draws COBOL0903.
      *> §2002:14.8.27.2 SR2 - each identifier a numeric elementary
      *>   item, identifier-1 an integer: MC TIMES (N line) and
      *>   VARYING IN4 BY TL (V lines) are legal. §2002:14.8.27.3 GR7:
      *>   MC = 3 at the start -> N=0003. GR9 d: IN4 from 1 by 2 until
      *>   IN4 > 7 -> 1 3 5 7.
      *> §2002:14.8.27.2 SR5 a - an index-name in VARYING or AFTER
      *>   takes integer FROM/BY identifiers: VARYING TX FROM TL1 BY
      *>   TL (TL1 = 1, TL = 2, until TX > 5) -> occurrences 1 3 5;
      *>   AFTER TX FROM TL1 BY TL UNTIL TX > 3 under VARYING W-N 1..2
      *>   -> 1/1 1/3 2/1 2/3 (GR9 e resets TX for each W-N).
      *> §2002:14.8.27.2 SR6 a, b - an index-name in FROM takes an
      *>   integer VARYING and BY identifier: VARYING IN4 FROM TX BY
      *>   TL2 (TX at occurrence 2, TL2 = 1, until IN4 > 3) -> 2 3;
      *>   the initialization value is the occurrence number of TX.
      *>   The AFTER arm: AFTER IN4 FROM TX BY TL2 UNTIL IN4 > 3 under
      *>   VARYING W-N 1..1 (TX still at occurrence 2) -> 1/2 1/3;
      *>   GR9 e: IN4 = 4 resets IN4, W-N becomes 2, condition-1 true.
      *> Fails if a CD integer item is refused in any of these places
      *> or its value is read from the wrong positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N  PIC 9(4) VALUE 0.
       01 W-X  PIC 9(4).
       01 T.
          05 TE PIC X OCCURS 9 INDEXED BY TX.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL
           MESSAGE COUNT IS MC.
       01 INREC.
          05 FILLER PIC X(12).
          05 IN4    PIC 9(4).
          05 TL1    PIC 9.
          05 TL2    PIC 9.
          05 FILLER PIC X(69).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 3 TO MC.
           PERFORM MC TIMES
               ADD 1 TO W-N
           END-PERFORM.
           DISPLAY "N=" W-N.
           MOVE 2 TO TL.
           PERFORM VARYING IN4 FROM 1 BY TL UNTIL IN4 > 7
               DISPLAY "V=" IN4
           END-PERFORM.
           MOVE 1 TO TL1.
           PERFORM VARYING TX FROM TL1 BY TL UNTIL TX > 5
               SET W-X TO TX
               DISPLAY "X=" W-X
           END-PERFORM.
           PERFORM VARYING W-N FROM 1 BY 1 UNTIL W-N > 2
                   AFTER TX FROM TL1 BY TL UNTIL TX > 3
               SET W-X TO TX
               DISPLAY "A=" W-N "/" W-X
           END-PERFORM.
           MOVE 1 TO TL2.
           SET TX TO 2.
           PERFORM VARYING IN4 FROM TX BY TL2 UNTIL IN4 > 3
               DISPLAY "Y=" IN4
           END-PERFORM.
           PERFORM VARYING W-N FROM 1 BY 1 UNTIL W-N > 1
                   AFTER IN4 FROM TX BY TL2 UNTIL IN4 > 3
               DISPLAY "Z=" W-N "/" IN4
           END-PERFORM.
           GOBACK.
       END PROGRAM G2PRF01.
      *>--- test
      *> id: g2prf04_index_from_cd_noninteger
      *> rules: [2002-SR-14.8.27.2-5]
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR5 a - with an index-name in VARYING, "The
      *>   identifier in the associated FROM and BY phrases shall
      *>   reference an integer data item." FROM IN9V (9V9, a CD
      *>   record item) is refused at the PERFORM line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRF04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N  PIC 9(4) VALUE 0.
       01 T.
          05 TE PIC X OCCURS 9 INDEXED BY TX.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 IN4    PIC 9(4).
          05 IN9V   PIC 9V9.
          05 FILLER PIC X(69).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING TX FROM IN9V BY 1 UNTIL TX > 2
               ADD 1 TO W-N
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g2prf05_index_by_cd_noninteger
      *> rules: [2002-SR-14.8.27.2-5]
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR5 a - with an index-name in VARYING, the
      *>   BY identifier shall reference an integer data item. BY IN9V
      *>   (9V9, a CD record item) is refused at the PERFORM line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRF05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N  PIC 9(4) VALUE 0.
       01 T.
          05 TE PIC X OCCURS 9 INDEXED BY TX.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 IN4    PIC 9(4).
          05 IN9V   PIC 9V9.
          05 FILLER PIC X(69).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING TX FROM 1 BY IN9V UNTIL TX > 2
               ADD 1 TO W-N
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g2prf08_index_from_literal_zero
      *> rules: [2002-SR-14.8.27.2-5]
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR5 b - with an index-name in VARYING, "The
      *>   literal in the associated FROM phrase shall be a positive
      *>   integer." FROM 0 is not positive: refused at the PERFORM
      *>   line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRF08.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N  PIC 9(4) VALUE 0.
       01 T.
          05 TE PIC X OCCURS 9 INDEXED BY TX.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 IN4    PIC 9(4).
          05 IN9V   PIC 9V9.
          05 FILLER PIC X(69).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING TX FROM 0 BY 1 UNTIL TX > 2
               ADD 1 TO W-N
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g2prf09_index_by_literal_noninteger
      *> rules: [2002-SR-14.8.27.2-5]
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR5 c - with an index-name in VARYING, "The
      *>   literal in the associated BY phrase shall be a nonzero
      *>   integer." BY 1.5 is not an integer: refused at the PERFORM
      *>   line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRF09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N  PIC 9(4) VALUE 0.
       01 T.
          05 TE PIC X OCCURS 9 INDEXED BY TX.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 IN4    PIC 9(4).
          05 IN9V   PIC 9V9.
          05 FILLER PIC X(69).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING TX FROM 1 BY 1.5 UNTIL TX > 2
               ADD 1 TO W-N
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g2prf06_cd_noninteger_from_index
      *> rules: [2002-SR-14.8.27.2-6]
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR6 a - with an index-name in FROM, "The
      *>   identifier in the associated VARYING or AFTER phrase shall
      *>   reference an integer data item." VARYING IN9V (9V9, a CD
      *>   record item) FROM TX is refused at the PERFORM line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRF06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N  PIC 9(4) VALUE 0.
       01 T.
          05 TE PIC X OCCURS 9 INDEXED BY TX.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 IN4    PIC 9(4).
          05 IN9V   PIC 9V9.
          05 FILLER PIC X(69).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING IN9V FROM TX BY 1 UNTIL IN9V > 2
               ADD 1 TO W-N
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g2prf07_from_index_by_cd_noninteger
      *> rules: [2002-SR-14.8.27.2-6]
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR6 b - with an index-name in FROM, "The
      *>   identifier in the associated BY phrase shall reference an
      *>   integer data item." BY IN9V (9V9, a CD record item) is
      *>   refused at the PERFORM line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRF07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N  PIC 9(4) VALUE 0.
       01 T.
          05 TE PIC X OCCURS 9 INDEXED BY TX.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 IN4    PIC 9(4).
          05 IN9V   PIC 9V9.
          05 FILLER PIC X(69).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING IN4 FROM TX BY IN9V UNTIL IN4 > 2
               ADD 1 TO W-N
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g2prf10_from_index_by_literal_noninteger
      *> rules: [2002-SR-14.8.27.2-6]
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR6 c - with an index-name in FROM, "The
      *>   literal in the associated BY phrase shall be an integer."
      *>   BY 1.5 is not an integer: refused at the PERFORM line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRF10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N  PIC 9(4) VALUE 0.
       01 T.
          05 TE PIC X OCCURS 9 INDEXED BY TX.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 IN4    PIC 9(4).
          05 IN9V   PIC 9V9.
          05 FILLER PIC X(69).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING IN4 FROM TX BY 1.5 UNTIL IN4 > 2
               ADD 1 TO W-N
           END-PERFORM.
           STOP RUN.
