      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c04_arith_mixed_descriptions
      *> rules: [GR-14.7.7-1, 1985-GR-VI.6.4.4-1, 1985-GR-VI.6.8.4-4]
      *> accept: [85]
      *>---
      *> ISO §2023:14.7.7 GR1 — operands of DIFFERENT descriptions need
      *>   no user conversion; alignment is supplied by the statement.
      *> "The data descriptions of the operands need not be the same;
      *>  any necessary conversion and decimal point alignment is
      *>  supplied throughout the calculation."
      *> cite.py --check 14.7.7 "The data descriptions of the operands
      *>   need not be the same; any necessary conversion and decimal
      *>   point alignment is supplied throughout the calculation"
      *>   -> OK §2023:14.7.7 GR1
      *> Four operands, four different descriptions (usage, scale,
      *> sign form): A S9(3)V9 DISPLAY = -12.5; B 9V99 BINARY = 3.75;
      *> C 99V999 PACKED-DECIMAL = 10.125; D S99 SIGN LEADING SEPARATE
      *> = -7. Every result is exact decimal arithmetic after
      *> alignment, then stored per the (edited) receiver:
      *>   "1    -5.625"  ADD A B C D GIVING ----9.999:
      *>                  -12.5 + 3.75 + 10.125 - 7 = -5.625.
      *>   "2 37.97"      MULTIPLY B BY C GIVING 99.99 ROUNDED:
      *>                  3.75 x 10.125 = 37.96875 -> 37.97.
      *>   "3 -3.33"      COMPUTE -9.99 = A / B: -3.333.. truncated.
      *>   "4 17.1"       SUBTRACT D FROM C GIVING 99.9:
      *>                  10.125 - (-7) = 17.125 truncated -> 17.1.
      *>   "5 +0091.25"   COMPUTE +9(4).99 = A * D + B:
      *>                  87.5 + 3.75 = 91.25.
      *>   "6 -01.45"     DIVIDE D INTO C GIVING -99.99 ROUNDED:
      *>                  10.125 / -7 = -1.4464.. -> -1.45.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(3)V9 VALUE -12.5.
       01 B  PIC 9V99 BINARY VALUE 3.75.
       01 C  PIC 99V999 PACKED-DECIMAL VALUE 10.125.
       01 D  PIC S99 SIGN LEADING SEPARATE VALUE -7.
       01 R1 PIC ----9.999.
       01 R2 PIC 99.99.
       01 R3 PIC -9.99.
       01 R4 PIC 99.9.
       01 R5 PIC +9(4).99.
       01 R6 PIC -99.99.
       PROCEDURE DIVISION.
       MAIN.
           ADD A B C D GIVING R1.
           DISPLAY "1 " R1.
           MULTIPLY B BY C GIVING R2 ROUNDED.
           DISPLAY "2 " R2.
           COMPUTE R3 = A / B.
           DISPLAY "3 " R3.
           SUBTRACT D FROM C GIVING R4.
           DISPLAY "4 " R4.
           COMPUTE R5 = A * D + B.
           DISPLAY "5 " R5.
           DIVIDE D INTO C GIVING R6 ROUNDED.
           DISPLAY "6 " R6.
           EXIT PROGRAM.
       END PROGRAM L1C04N.
      *>--- test
      *> id: pb5386_arith_receiver_identified_at_store
      *> rules: [GR-14.7.7-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5386. The result is stored in each resulting data
      *> item "in the left-to-right order in which the receiving data
      *> items are specified in the statement. Item identification for
      *> the receiving data items is done as each data item is
      *> accessed" (ISO 14.7.7 4) b); 1985 VI.6.4.6). For DIVIDE
      *> format 5, "If identifier-4 is subscripted, the subscript is
      *> evaluated immediately before the remainder is stored" (1985
      *> VI.6.11.4 GR4). I is in a record a REDEFINES shares, the
      *> subscript form that was evaluated once before the statement
      *> ran (ADD stored into WE (1)): each receiver's subscript reads
      *> I after the receivers to its left were stored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5386AR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 I PIC 9 VALUE 1.
       01  B REDEFINES A PIC X.
       01  WT.
           05 WE PIC 9 OCCURS 3 VALUE 0.
       01  WR.
           05 WQ PIC 9 OCCURS 3 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO I, WE (I).
           DISPLAY "ADD WT[" WT "] I=" A.
           MOVE 1 TO I. MOVE ZERO TO WT.
           COMPUTE I, WE (I) = 3.
           DISPLAY "COMPUTE WT[" WT "] I=" A.
           MOVE 1 TO I.
           DIVIDE 7 BY 2 GIVING I REMAINDER WQ (I).
           DISPLAY "DIVIDE WR[" WR "] I=" A.
           EXIT PROGRAM.
       END PROGRAM PB5386AR.
      *>--- test
      *> id: l1c04_arith_multiple_receivers
      *> rules: [GR-14.7.7-4, 1985-GR-VI.6.4.6-1, 1985-GR-VI.6.4.6-2, 1985-GR-VI.6.8.4-4, 1985-GR-VI.6.26.4-1]
      *> accept: [85]
      *>---
      *> ISO §2023:14.7.7 GR4 — multiple resultant identifiers: one
      *>   intermediate, stored left to right, receivers identified as
      *>   accessed; size error per receiver; NOTE 3 overlap.
      *> Rule 4 fragments, each --check'ed (cite.py labels every
      *> paragraph of rule 4, b) and NOTE 3 included, "4) a)"):
      *> cite.py --check 14.7.7 "The initial evaluation of the
      *>   statement is done and the result of this operation is
      *>   placed in an intermediate data item" -> OK §2023:14.7.7 GR4a
      *> cite.py --check 14.7.7 "All item identification for the data
      *>   items involved in the initial evaluation is done at the
      *>   start of the execution of the statement" -> OK §2023:14.7.7 GR4a
      *> cite.py --check 14.7.7 "If the size error condition is raised
      *>   during the initial evaluation, none of the resultant data
      *>   items are changed" -> OK §2023:14.7.7 GR4a
      *> cite.py --check 14.7.7 "in the left-to-right order in which
      *>   the receiving data items are specified in the statement"
      *>   -> OK §2023:14.7.7 GR4a   [text is 4) b)]
      *> cite.py --check 14.7.7 "Item identification for the receiving
      *>   data items is done as each data item is accessed unless it
      *>   was already done in step a" -> OK §2023:14.7.7 GR4a [is 4) b)]
      *> cite.py --check 14.7.7 "If the size error condition is raised
      *>   when attempting to store in a resulting data item, only
      *>   that data item remains unchanged" -> OK §2023:14.7.7 GR4a
      *>   [text is 4) b)]
      *> cite.py --check 14.7.7 "Those results in the receiving
      *>   operands are the same as if no receiving operand shared any
      *>   part of its storage area with any sending operand"
      *>   -> OK §2023:14.7.7 GR4a   [text is NOTE 3]
      *> cite.py --check 14.7.5 "if the divisor in a divide operation
      *>   or in a DIVIDE statement is zero" -> OK §2023:14.7.5 2)
      *> cite.py --check 14.7.5 "control is transferred to the
      *>   imperative-statement specified in the SIZE ERROR phrase"
      *>   -> OK §2023:14.7.5 3)
      *> Derivation (a wrong order/timing changes the line shown in []):
      *> 1 ADD X TO X Y, X=5 Y=1: intermediate 5 fixed first; X=5+5,
      *>   Y=1+5.                     "1 X=10 Y= 6"  [Y=11 if re-read]
      *> 2 COMPUTE X Y = X + 1, X=5: intermediate 6 for both.
      *>                              "2 X= 6 Y= 6"  [Y=07]
      *> 3 MULTIPLY X BY X Y, X=5 Y=2: multiplier 5 fixed; X=25 Y=10.
      *>                              "3 X=25 Y=10"  [Y=50]
      *> 4 ADD 1 TO I T (I), I=1: I stored first (2), then T (I) is
      *>   identified as accessed -> T(2).    "4 I=2 T=010"  [T=100]
      *> 5 COMPUTE I T (I) = 2, I=1: I=2, then T(2)=2.
      *>                              "5 I=2 T=020"
      *> 6 ADD T (I) TO I T (I), I=1, T=2,0,0: the sender T (I) is
      *>   identified at the start (T(1)=2); I=1+2=3; the receiver
      *>   T (I) is identified when accessed -> T(3)=0+2.
      *>                              "6 I=3 T=202"
      *> 7 ADD 5 TO S1 S2 ON SIZE ERROR, S1 PIC 9 = 7, S2 PIC 99 = 7:
      *>   12 does not fit S1 (size error, S1 unchanged), S2 = 12;
      *>   the imperative runs after the stores.
      *>                              "7 SE" then "7 S1=7 S2=12"
      *> 8 COMPUTE V W = 1 / Z0 ON SIZE ERROR, Z0 = 0: size error in
      *>   the initial evaluation - neither receiver changes.
      *>                              "8 SE" then "8 V=3 W=4"
      *> 9 NOTE 3: GR REDEFINES GA (A1=34 A2=12, so GR=3412).
      *>   COMPUTE A1 A2 = GR - 3400: intermediate 12 for both, as if
      *>   no storage were shared.      "9 A1=12 A2=12" [A2=88 if GR
      *>   were re-read after A1's store: 1212 - 3400]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X  PIC 99.
       01 Y  PIC 99.
       01 I  PIC 9.
       01 TG.
          05 T PIC 9 OCCURS 3.
       01 S1 PIC 9.
       01 S2 PIC 99.
       01 V  PIC 9.
       01 W  PIC 9.
       01 Z0 PIC 9 VALUE 0.
       01 GA.
          05 A1 PIC 99.
          05 A2 PIC 99.
       01 GR REDEFINES GA PIC 9(4).
       01  X-E PIC Z9.
       01  Y-E PIC Z9.
       01  I-E PIC X.
       01  S1-E PIC X.
       01  S2-E PIC Z9.
       01  V-E PIC X.
       01  W-E PIC X.
       01  A1-E PIC Z9.
       01  A2-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO X. MOVE 1 TO Y.
           ADD X TO X Y.
           MOVE X TO X-E
           MOVE Y TO Y-E
           DISPLAY "1 X=" X-E " Y=" Y-E.
           MOVE 5 TO X. MOVE 0 TO Y.
           COMPUTE X Y = X + 1.
           MOVE X TO X-E
           MOVE Y TO Y-E
           DISPLAY "2 X=" X-E " Y=" Y-E.
           MOVE 5 TO X. MOVE 2 TO Y.
           MULTIPLY X BY X Y.
           MOVE X TO X-E
           MOVE Y TO Y-E
           DISPLAY "3 X=" X-E " Y=" Y-E.
           MOVE 1 TO I. MOVE ZERO TO TG.
           ADD 1 TO I T (I).
           MOVE I TO I-E
           DISPLAY "4 I=" I-E " T=" TG.
           MOVE 1 TO I. MOVE ZERO TO TG.
           COMPUTE I T (I) = 2.
           MOVE I TO I-E
           DISPLAY "5 I=" I-E " T=" TG.
           MOVE 1 TO I. MOVE "200" TO TG.
           ADD T (I) TO I T (I).
           MOVE I TO I-E
           DISPLAY "6 I=" I-E " T=" TG.
           MOVE 7 TO S1 S2.
           ADD 5 TO S1 S2
               ON SIZE ERROR DISPLAY "7 SE"
           END-ADD.
           MOVE S1 TO S1-E
           MOVE S2 TO S2-E
           DISPLAY "7 S1=" S1-E " S2=" S2-E.
           MOVE 3 TO V. MOVE 4 TO W.
           COMPUTE V W = 1 / Z0
               ON SIZE ERROR DISPLAY "8 SE"
           END-COMPUTE.
           MOVE V TO V-E
           MOVE W TO W-E
           DISPLAY "8 V=" V-E " W=" W-E.
           MOVE 34 TO A1. MOVE 12 TO A2.
           COMPUTE A1 A2 = GR - 3400.
           MOVE A1 TO A1-E
           MOVE A2 TO A2-E
           DISPLAY "9 A1=" A1-E " A2=" A2-E.
           EXIT PROGRAM.
       END PROGRAM L1C04O.
