      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1907_overlap_move
      *> rules: [GR-14.6.10-1, 1985-GR-VI.6.8.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO 14.6.10 1) - OVERLAPPING OPERANDS OF MOVE (AND ADD): AN UNDEFINED
      *> RESULT THAT WISEOWL COBOL DOCUMENTS AND PINS (kb/Work PB1907; D-OVL1
      *> and D-OVL2 in docs/CONFORMANCE.md section 3).
      *>
      *> THE RULES.
      *> 14.6.10 1): "When the data items are not described by the same data
      *>   description entry, the result of the statement is undefined."  OK
      *>   cite.py --check 14.6.10 -> 1).
      *> 14.6.10 2): "When the data items are described by the same data
      *>   description entry, the result of the statement is the same as if
      *>   the data items shared no part of their respective storage areas."
      *>   OK cite.py --check 14.6.10 -> 2).
      *> A.2 item 36: "Overlapping operands. The situations where the results
      *>   of an operation involving overlapping operands are undefined ..."
      *>   with b) "When one or more of the operands is reference-modified."
      *>   OK cite.py --check A.2 -> 36).
      *> 4.4 2): "A COBOL run unit that allows these situations to happen is a
      *>   conforming run unit" - so every result below conforms, and the
      *>   expected output is WiseOwl COBOL's documented choice, not a value
      *>   the standard derives.  OK cite.py --check 4.4 -> 2).
      *>
      *> THE DOCUMENTED CHOICE (CLAUDE.md rule 1: the ISO text is silent, so
      *> GnuCOBOL 3.2.0 decides, MEASURED with a built cobc, not read from
      *> its source).
      *>   SNAPSHOT: a MOVE reads its whole sender before it writes its
      *>   receiver: RM-*, RD-*, GRP-SUB, SUB-GRP, JUST-EQ (equal sizes,
      *>   no pad), NUM-SAME (identical descriptions), and ADD's NUM-ADD.
      *>   D-OVL2 (a): a JUSTIFIED RIGHT receiver with a shorter
      *>   alphanumeric sender has its leading pad positions space-filled
      *>   BEFORE the sender is read: JUST, JUST-SELF, JUST-GRP, JUST-IN,
      *>   JUST-LEAD.
      *>   D-OVL2 (b): a numeric DISPLAY receiver is set to zero BEFORE the
      *>   digits are taken from a differently described numeric DISPLAY
      *>   sender or from an alphanumeric sender: NUM-MOVE, NUM-SELF,
      *>   ALNUM-NUM, SLICE-NUM, NUM-NUM, NUM-SCALE.
      *> Both corners apply only where the overlap is a compile-time fact.
      *>
      *> WHY EACH LEG CAN FAIL: a compiler that snapshots every MOVE prints
      *> JUST=[A AB] and NUM-MOVE=[0234]; one that zero-fills or pads every
      *> MOVE would break the snapshot lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907OV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X     PIC X(6) VALUE "ABCDEF".
       01 Y     PIC X(6) VALUE "ABCDEF".
       01 R.
          05 R1 PIC X(6) VALUE "ABCDEF".
       01 RR REDEFINES R.
          05 FILLER PIC X.
          05 R2 PIC X(5).
       01 S.
          05 S1 PIC X(6) VALUE "ABCDEF".
       01 SS REDEFINES S.
          05 FILLER PIC X.
          05 S2 PIC X(5).
       01 G.
          05 GA PIC X(3) VALUE "ABC".
          05 GB PIC X(3) VALUE "DEF".
       01 J.
          05 J1 PIC X(4) VALUE "ABCD".
       01 JJ REDEFINES J.
          05 FILLER PIC X.
          05 J2 PIC X(3) JUSTIFIED RIGHT.
       01 N.
          05 N1 PIC 9(4) VALUE 1234.
       01 NN REDEFINES N.
          05 FILLER PIC X.
          05 N2 PIC 9(3).
       01 M.
          05 M1 PIC 9(4) VALUE 1234.
       01 MM REDEFINES M.
          05 FILLER PIC X.
          05 M2 PIC 9(3).
       01 JR    PIC X(4) JUSTIFIED RIGHT VALUE "ABCD".
       01 NR    PIC 9(4) VALUE 1234.
       01 Q     PIC X(5) VALUE "ABCDE".
       01 QR REDEFINES Q.
          05 FILLER PIC X.
          05 QJ PIC X(4) JUSTIFIED RIGHT.
       01 QG REDEFINES Q.
          05 QGG.
             10 QA PIC X.
             10 QB PIC X.
             10 QC PIC X.
       01 K.
          05 K1 PIC X(4) VALUE "ABCD".
       01 KK REDEFINES K.
          05 FILLER PIC X.
          05 K2 PIC X(3) JUSTIFIED RIGHT.
       01 L.
          05 L1 PIC X(6) VALUE "ABCDEF".
       01 LL REDEFINES L.
          05 FILLER PIC X.
          05 L2 PIC X(4) JUSTIFIED RIGHT.
       01 C.
          05 C1 PIC X(5) VALUE "12345".
       01 CC REDEFINES C.
          05 C2 PIC 9(3).
          05 FILLER PIC XX.
       01 F.
          05 F1 PIC 9(4) VALUE 1234.
       01 FF REDEFINES F.
          05 FILLER PIC X.
          05 F2 PIC 9(3).
       01 E.
          05 E1 PIC 9(4) VALUE 1234.
       01 EE REDEFINES E.
          05 E2 PIC 9(3)V9.
       01 A.
          05 A1 PIC 9(2) VALUE 12.
          05 A1B PIC 9 VALUE 3.
       01 AA REDEFINES A.
          05 FILLER PIC X.
          05 A2 PIC 9(2).
       01  NR-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE X(1:5) TO X(2:5)
           DISPLAY "RM-FWD=[" X "]"
           MOVE "ABCDEF" TO X
           MOVE X(2:5) TO X(1:5)
           DISPLAY "RM-BWD=[" X "]"
           MOVE R1 TO R2
           DISPLAY "RD-FWD=[" R1 "]"
           MOVE S2 TO S1
           DISPLAY "RD-BWD=[" S1 "]"
           MOVE G TO GB
           DISPLAY "GRP-SUB=[" G "]"
           MOVE "ABCDEF" TO G
           MOVE GB TO G
           DISPLAY "SUB-GRP=[" G "]"
           MOVE Y(1:3) TO Y(2:5)
           DISPLAY "RM-PAD=[" Y "]"
           MOVE J1(1:2) TO J2
           DISPLAY "JUST=[" J "]"
           MOVE N2 TO N1
           DISPLAY "NUM-MOVE=[" N "]"
           ADD M2 TO M1
           DISPLAY "NUM-ADD=[" M "]"
           MOVE JR(1:2) TO JR
           DISPLAY "JUST-SELF=[" JR "]"
           MOVE NR(1:3) TO NR
           MOVE NR TO NR-E
           DISPLAY "NUM-SELF=[" NR-E "]"
           MOVE QGG TO QJ
           DISPLAY "JUST-GRP=[" Q "]"
           MOVE K1(2:2) TO K2
           DISPLAY "JUST-IN=[" K "]"
           MOVE L1(4:2) TO L2
           DISPLAY "JUST-LEAD=[" L "]"
           MOVE "ABCD" TO J1
           MOVE J1(1:3) TO J2
           DISPLAY "JUST-EQ=[" J "]"
           MOVE C1 TO C2
           DISPLAY "ALNUM-NUM=[" C "]"
           MOVE "12345" TO C1
           MOVE C1(1:3) TO C2
           DISPLAY "SLICE-NUM=[" C "]"
           MOVE F2 TO F1
           DISPLAY "NUM-NUM=[" F "]"
           MOVE E1 TO E2
           DISPLAY "NUM-SCALE=[" E "]"
           MOVE A1 TO A2
           DISPLAY "NUM-SAME=[" A "]"
           EXIT PROGRAM.
       END PROGRAM PB1907OV.
      *>--- test
      *> id: pb1910_overlap_in_place_move
      *> rules: [GR-14.6.10-1, 1985-GR-VI.6.8.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. The test pins WiseOwl's documented result of a move between overlapping operands,
      *> which the standard leaves undefined ("the result of the statement is undefined", §2023:14.6.10 GR1).
      *>
      *> ISO 14.6.10 1) - OVERLAPPING OPERANDS OF MOVE: AN UNDEFINED RESULT
      *> THAT WISEOWL COBOL DOCUMENTS AND PINS (kb/Work PB1910, PB1907;
      *> D-OVL2 in docs/CONFORMANCE.md section 3).
      *>
      *> 14.6.10 1): "When the data items are not described by the same data
      *>   description entry, the result of the statement is undefined."  OK
      *>   cite.py --check 14.6.10 -> 1).
      *> 4.4 2): "A COBOL run unit that allows these situations to happen is
      *>   a conforming run unit" - so every result below conforms, and the
      *>   expected output is WiseOwl COBOL's documented choice, not a value
      *>   the standard derives.  OK cite.py --check 4.4 -> 2).
      *>
      *> THE DOCUMENTED CHOICE (CLAUDE.md rule 1: the ISO text is silent, so
      *> GnuCOBOL 3.2.0 decides, MEASURED with a built cobc): a numeric
      *> DISPLAY or alphanumeric sender is converted into a numeric DISPLAY
      *> or PACKED-DECIMAL receiver IN PLACE - the receiver is cleared and
      *> then written one digit (one digit pair) at a time, each taken from
      *> the sender's bytes AS THE STORAGE THEN HOLDS THEM.  So:
      *>   PK-HEAD   the receiver over the sender's first bytes reads the
      *>             cleared bytes: 123456 gives 00456.
      *>   PK-TAIL   over the last bytes the second pair is formed from the
      *>             byte the first pair has just written: 23300, which is
      *>             neither the snapshot (23456) nor "clear, then convert"
      *>             (23000).
      *>   SMEAR-N   a receiver to the right of the sender's digits repeats
      *>             the first digit read: 9(4) over bytes 4-7 of 123456
      *>             gives 3333.
      *>   SMEAR-X   the same from an alphanumeric sender.
      *>   P-SIGN    a PACKED sender's digits are a snapshot but its sign is
      *>             read from its last byte after the receiver is stored.
      *>   PP-TAIL, PP-SEND, PP-PACK   a P position stores no byte, only the
      *>             scale: the library's offsets count the STORED digits, so
      *>             9(3)PP PACKED-DECIMAL over the tail of 123456 shows 23300,
      *>             9(4)PP (123400) into 9(5) PACKED-DECIMAL over bytes 2-4
      *>             shows 00000 and a 9(3)PP PACKED-DECIMAL sender holding
      *>             12300 into 9(4) over its bytes 2-5 gives 2300.
      *>   PP-OUT, PP-LOW   the sender's digit positions and the receiver's
      *>             share no decimal position (123456 into PP9(3) PACKED-
      *>             DECIMAL; .001234 into 9(5) PACKED-DECIMAL): libcob then
      *>             reads past the sender or writes past the receiver, which
      *>             no rule describes, so the snapshot stands: zero.
      *> It applies only where the overlap is a compile-time fact.
      *>
      *> WHY EACH LEG CAN FAIL: a compiler that snapshots every MOVE prints
      *> PK-HEAD=23456 and SMEAR-N=3456; one that clears the receiver and
      *> then converts prints PK-TAIL=23000 and SMEAR-N=0000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1910IP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1.
          05 AD PIC 9(6) VALUE 123456.
       01 A2 REDEFINES A1.
          05 AP PIC 9(5) PACKED-DECIMAL.
          05 FILLER PIC X(3).
       01 B1.
          05 BD PIC 9(6) VALUE 123456.
       01 B2 REDEFINES B1.
          05 FILLER PIC X(3).
          05 BP PIC 9(5) PACKED-DECIMAL.
       01 C1.
          05 CS6 PIC 9(6) VALUE 123456.
          05 FILLER PIC X(2) VALUE SPACES.
       01 C2 REDEFINES C1.
          05 FILLER PIC X(3).
          05 CN PIC 9(4).
          05 FILLER PIC X.
       01 D1.
          05 DX PIC X(6) VALUE "123456".
          05 FILLER PIC X(2) VALUE SPACES.
       01 D2 REDEFINES D1.
          05 FILLER PIC X(3).
          05 DN PIC 9(4).
          05 FILLER PIC X.
       01 E1.
          05 EX PIC X(6) VALUE "123456".
          05 FILLER PIC X(2) VALUE SPACES.
       01 E2 REDEFINES E1.
          05 FILLER PIC X(4).
          05 EN PIC 9(4).
       01 F1.
          05 FP PIC S9(7) PACKED-DECIMAL VALUE -1234567.
          05 FILLER PIC X VALUE SPACE.
       01 F2 REDEFINES F1.
          05 FS PIC S9(4) SIGN IS LEADING SEPARATE.
       01 G1.
          05 GD PIC 9(6) VALUE 123456.
          05 FILLER PIC X(8) VALUE SPACES.
       01 G2 REDEFINES G1.
          05 FILLER PIC X(3).
          05 GP PIC 9(3)PP PACKED-DECIMAL.
       01 H1.
          05 HD PIC 9(4)PP VALUE 123400.
          05 FILLER PIC X(8) VALUE SPACES.
       01 H2 REDEFINES H1.
          05 FILLER PIC X.
          05 HP PIC 9(5) PACKED-DECIMAL.
       01 I1.
          05 IP PIC 9(3)PP PACKED-DECIMAL VALUE 12300.
          05 FILLER PIC X(8) VALUE SPACES.
       01 I2 REDEFINES I1.
          05 FILLER PIC X.
          05 IN-D PIC 9(4).
       01 J1.
          05 JD PIC 9(6) VALUE 123456.
          05 FILLER PIC X(8) VALUE SPACES.
       01 J2 REDEFINES J1.
          05 FILLER PIC X(3).
          05 JP PIC PP9(3) PACKED-DECIMAL.
       01 K1.
          05 KD PIC PP9(4) VALUE .001234.
          05 FILLER PIC X(8) VALUE SPACES.
       01 K2 REDEFINES K1.
          05 FILLER PIC X.
          05 KP PIC 9(5) PACKED-DECIMAL.
       01  CN-E PIC ZZZ9.
       01  DN-E PIC ZZZ9.
       01  EN-E PIC ZZZ9.
       01  FS-E PIC +9999.
       01  IN-D-E PIC ZZZ9.
       01  AP-E PIC ZZZZ9.
       01  BP-E PIC ZZZZ9.
       01  GP-E PIC ZZZZ9.
       01  HP-E PIC ZZZZ9.
       01  JP-E PIC .99999.
       01  KP-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE AD TO AP
           MOVE AP TO AP-E
           DISPLAY "PK-HEAD=" AP-E
           MOVE BD TO BP
           MOVE BP TO BP-E
           DISPLAY "PK-TAIL=" BP-E
           MOVE CS6 TO CN
           MOVE CN TO CN-E
           DISPLAY "SMEAR-N=" CN-E
           MOVE DX TO DN
           MOVE DN TO DN-E
           DISPLAY "SMEAR-X=" DN-E
           MOVE EX TO EN
           MOVE EN TO EN-E
           DISPLAY "SMEAR-X4=" EN-E
           MOVE FP TO FS
           MOVE FS TO FS-E
           DISPLAY "P-SIGN=" FS-E
           MOVE GD TO GP
           MOVE GP TO GP-E
           DISPLAY "PP-TAIL=" GP-E
           MOVE HD TO HP
           MOVE HP TO HP-E
           DISPLAY "PP-SEND=" HP-E
           MOVE IP TO IN-D
           MOVE IN-D TO IN-D-E
           DISPLAY "PP-PACK=" IN-D-E
           MOVE JD TO JP
           MOVE JP TO JP-E
           DISPLAY "PP-OUT=" JP-E
           MOVE KD TO KP
           MOVE KP TO KP-E
           DISPLAY "PP-LOW=" KP-E
           EXIT PROGRAM.
       END PROGRAM PB1910IP.
      *>--- test
      *> id: l1c09_overlap_same_entry
      *> rules: [GR-14.6.10-2, 1985-GR-VI.6.8.4-4]
      *> accept: [85]
      *>---
      *> ISO §2023:14.6.10 GR2 — overlapping operands described by the same
      *> data description entry give the no-sharing result.
      *> Rule: "When the data items are described by the same data
      *> description entry, the result of the statement is the same as
      *> if the data items shared no part of their respective storage
      *> areas."
      *> cite.py: OK  §2023:14.6.10 GR2  (Overlapping operands)
      *> cite.py: OK  §2023:14.9.2.4 GR1  (General rules) ADD format 1: "the
      *>          sum of such operands. The sum of the initial
      *>            evaluation
      *>          and the value of the data item referenced by
      *>          identifier-2 is stored as the new value"
      *> Each statement below names ONE entry as both sending and
      *> receiving operand; the expected value is what the statement
      *> yields when the sending operand is a separate copy:
      *>   A=7:  ADD A TO A          -> 7 + 7 = 14          "A=  14"
      *>   B=3:  MULTIPLY B BY B     -> 3 * 3 = 9           "B=   9"
      *>   N=10: ADD N N N TO N      -> initial evaluation
      *>         10+10+10 = 30, + 10 = 40 (a store after each
      *>         addend would give 80)                      "N=  40"
      *>   N=40: DIVIDE N INTO N     -> 40 / 40 = 1         "N=   1"
      *>   N=10: SUBTRACT N FROM N   -> 10 - 10 = 0         "N=   0"
      *>   C=5:  COMPUTE C = C * 2 + C / 5 -> 10 + 1 = 11.00
      *>         (PIC 9(3)V99 DISPLAY shows digits only)    "C=01100"
      *>   E(2)="XYZ042", I=J=2: MOVE E (I) TO E (J) -> the
      *>         same occurrence, unchanged                 "E=XYZ042"
      *>   G="ABCD1234": MOVE G TO G -> unchanged           "G=ABCD1234"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C09A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 7.
       01 B PIC 9(4) VALUE 3.
       01 N PIC 9(4) VALUE 10.
       01 C PIC 9(3)V99 VALUE 5.
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 2.
       01 TBL.
          05 E PIC X(6) OCCURS 3 TIMES.
       01 G PIC X(8) VALUE "ABCD1234".
       01  A-E PIC ZZZ9.
       01  B-E PIC ZZZ9.
       01  N-E PIC ZZZ9.
       01  C-E PIC ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD A TO A.
           MOVE A TO A-E
           DISPLAY "A=" A-E.
           MULTIPLY B BY B.
           MOVE B TO B-E
           DISPLAY "B=" B-E.
           ADD N N N TO N.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           DIVIDE N INTO N.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           MOVE 10 TO N.
           SUBTRACT N FROM N.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           COMPUTE C = C * 2 + C / 5.
           MOVE C TO C-E
           DISPLAY "C=" C-E.
           MOVE "ABC001" TO E (1).
           MOVE "XYZ042" TO E (2).
           MOVE "QQQ999" TO E (3).
           MOVE E (I) TO E (J).
           DISPLAY "E=" E (2).
           MOVE G TO G.
           DISPLAY "G=" G.
           EXIT PROGRAM.
       END PROGRAM L1C09A.
