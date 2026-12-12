      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_5_2
      *> rules: [1985-FMT-VI.6.5.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.5.2 (THE ACCEPT STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCDT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS CON-DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DATE     PIC 9(6) VALUE ZERO.
       01  WS-DATE-R REDEFINES WS-DATE.
           05  WS-YY   PIC 99.
           05  WS-MM   PIC 99.
           05  WS-DD   PIC 99.
       01  WS-DAY      PIC 9(5) VALUE ZERO.
       01  WS-DAY-R REDEFINES WS-DAY.
           05  WS-DYY  PIC 99.
           05  WS-DDD  PIC 999.
       01  WS-DOW      PIC 9 VALUE ZERO.
       01  WS-TIME     PIC 9(8) VALUE 99999999.
       01  WS-TIME-R REDEFINES WS-TIME.
           05  WS-HH   PIC 99.
           05  WS-MI   PIC 99.
           05  WS-SS   PIC 99.
           05  WS-HS   PIC 99.
       01  WS-IN       PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT WS-DATE FROM DATE.
           IF WS-MM > 0 AND WS-MM < 13 AND WS-DD > 0 AND WS-DD < 32
               DISPLAY "DATE OK"
           ELSE
               DISPLAY "DATE BAD".
           ACCEPT WS-DAY FROM DAY.
           IF WS-DDD > 0 AND WS-DDD < 367
               DISPLAY "DAY OK"
           ELSE
               DISPLAY "DAY BAD".
           ACCEPT WS-DOW FROM DAY-OF-WEEK.
           IF WS-DOW > 0 AND WS-DOW < 8
               DISPLAY "DAY-OF-WEEK OK"
           ELSE
               DISPLAY "DAY-OF-WEEK BAD".
           ACCEPT WS-TIME FROM TIME.
           IF WS-HH < 24 AND WS-MI < 60 AND WS-SS < 60
               DISPLAY "TIME OK"
           ELSE
               DISPLAY "TIME BAD".
           IF WS-DOW = 9
               ACCEPT WS-IN
               ACCEPT WS-IN FROM CON-DEV
               DISPLAY WS-IN.
           EXIT PROGRAM.
       END PROGRAM ACCDT.
      *>--- test
      *> id: g85_z05
      *> rules: [1985-GR-VI.6.5.4-1, 1985-GR-VI.6.5.4-5]
      *> accept: [85]
      *> stdin: g85_z05.in
      *>---
      *> §1985:VI.6.5.4 GR1 - ACCEPT transfers data from the device
      *> and it REPLACES the receiver's content: every receiver starts
      *> full of another letter and none of it survives (lines A, B,
      *> C). The conversion is the implementor's (docs/conformance/7/
      *> DOC-A.1-1.md): a numeric DISPLAY receiver reads the decimal
      *> form over its own size, so the text '  7' stores 7 and shows
      *> 007 (line N; stored as characters it would show '  7'), and
      *> ADD 1 then gives 008 (line M).
      *> §1985:VI.6.5.4 GR5 - with no FROM the implementor's standard
      *> device is used: standard input (docs/conformance/7/
      *> DOC-A.1-2.md), which SYSIN also names, so the four input
      *> lines arrive in order across ACCEPTs with and without FROM
      *> (lines A-C; another default device leaves A, N, C unfilled).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85Z05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSIN IS IN-DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A10   PIC X(10) VALUE "ZZZZZZZZZZ".
       01  B10   PIC X(10) VALUE "YYYYYYYYYY".
       01  N3    PIC 9(3)  VALUE 999.
       01  C10   PIC X(10) VALUE "XXXXXXXXXX".
       01  N3-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           ACCEPT A10.
           DISPLAY "A[" A10 "]".
           ACCEPT B10 FROM IN-DEV.
           DISPLAY "B[" B10 "]".
           ACCEPT N3.
           MOVE N3 TO N3-E
           DISPLAY "N[" N3-E "]".
           ADD 1 TO N3.
           MOVE N3 TO N3-E
           DISPLAY "M[" N3-E "]".
           ACCEPT C10.
           DISPLAY "C[" C10 "]".
           EXIT PROGRAM.
       END PROGRAM G85Z05.
      *>--- test
      *> id: g85_z06
      *> rules: [1985-GR-VI.6.5.4-2, 1985-GR-VI.6.5.4-3, 1985-GR-VI.6.5.4-4]
      *> accept: [85]
      *> stdin: g85_z06.in
      *>---
      *> §1985:VI.6.5.4 GR3 - a transfer of the receiver's own size
      *> is stored in it whole: an 80-character record (GR2's size,
      *> docs/conformance/7/DOC-A.1-5.md) into PIC X(80) preset to Q,
      *> lines 1 and 2: a lost, shifted or truncated character or a
      *> surviving Q changes them (line 2 reads the same under a
      *> whole-line transfer, which GR4 b also cuts to 80).
      *> Line 4 is GR4 a (X(160) stores a record and requests more)
      *> plus the determination for a portion one record fills
      *> exactly; it is not GR3's. Lines 3 and 5: every ACCEPT begins
      *> at a new line of the device (DOC-A.1-5.md as corrected);
      *> line 6: end of input leaves spaces (DOC-A.1-5.md).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85Z06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R80   PIC X(80) VALUE ALL "Q".
       01  R5    PIC X(5).
       01  R160  PIC X(160) VALUE ALL "Q".
       PROCEDURE DIVISION.
       P1.
           ACCEPT R80.
           DISPLAY "1[" R80 "]".
           MOVE ALL "Q" TO R80.
           ACCEPT R80.
           DISPLAY "2[" R80 "]".
           ACCEPT R5.
           DISPLAY "3[" R5 "]".
           ACCEPT R160.
           DISPLAY "4[" R160 "]".
           ACCEPT R5.
           DISPLAY "5[" R5 "]".
           MOVE "QQQQQ" TO R5.
           ACCEPT R5.
           DISPLAY "6[" R5 "]".
           EXIT PROGRAM.
       END PROGRAM G85Z06.
      *>--- test
      *> id: g85_z08
      *> rules: [1985-GR-VI.6.5.4-2, 1985-GR-VI.6.5.4-3, 1985-GR-VI.6.5.4-4]
      *> accept: [85]
      *> stdin: g85_z08.in
      *>---
      *> §1985:VI.6.5.4 GR2 - the implementor defines the transfer
      *> size: one 80-character record, a shorter line padded with
      *> spaces, a longer line consecutive records, end of input
      *> leaving spaces (docs/conformance/7/DOC-A.1-5.md). Line 3:
      *> a 90-character line is two records, the second padded;
      *> line 4: 'WXYZ' is a whole padded record before 'XY' (a
      *> line-sized transfer would give WXYZXY); line 7: end of input.
      *> §1985:VI.6.5.4 GR3 - an 80-character receiver takes an
      *> 80-character line whole (line 1).
      *> §1985:VI.6.5.4 GR4 a - a wider receiver stores each record
      *> left-aligned in the positions not yet occupied and requests
      *> more (lines 3, 4); b - where the record exceeds the receiver
      *> or the portion left, the leftmost characters are stored and
      *> the rest ignored (lines 2, 3, 4, 5). Line 6 is the
      *> determination: every ACCEPT begins at a new line (DOC-A.1-5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85Z08.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R80   PIC X(80).
       01  R5    PIC X(5).
       01  R170  PIC X(170).
       01  R100  PIC X(100).
       PROCEDURE DIVISION.
       P1.
           ACCEPT R80.
           DISPLAY "1[" R80 "]".
           ACCEPT R5.
           DISPLAY "2[" R5 "]".
           ACCEPT R170.
           DISPLAY "3[" R170 "]".
           ACCEPT R100.
           DISPLAY "4[" R100 "]".
           ACCEPT R5.
           DISPLAY "5[" R5 "]".
           ACCEPT R5.
           DISPLAY "6[" R5 "]".
           MOVE "QQQQQ" TO R5.
           ACCEPT R5.
           DISPLAY "7[" R5 "]".
           EXIT PROGRAM.
       END PROGRAM G85Z08.
      *>--- test
      *> id: g85_pb5856
      *> rules: [1985-GR-VI.6.5.4-4]
      *> accept: [85]
      *> portable: unverified
      *> stdin: g85_pb5856.in
      *>---
      *> kb/Work PB6842: NOT PORTABLE. The test ACCEPTs characters into COMP, COMP-3 and signed items and reads their values: the
      *> conversion of the transferred data is the implementor's (§1985:VI.6.5.4 GR1) and a computational item's representation is
      *> the implementor's (§1985:VI.5.14.4 GR4). COMP-3 is also no usage of the 1985 USAGE format (§1985:VI.5.14.2).
      *>
      *> §1985:VI.6.5.4 GR4b - when the device transfers more than the
      *> receiving item holds, only the leftmost characters of the
      *> transferred data are stored and the rest are ignored. The
      *> size compared is the item's size in standard data format,
      *> §1985:IV.4.3.4, whatever its USAGE: four characters for
      *> PIC 9(4) as DISPLAY, COMP or COMP-3. The conversion of those
      *> characters is the implementor's (GR1, docs/conformance/7/
      *> DOC-A.1-1.md), but characters five to eight cannot decide
      *> the value. From the record 12345678, D4, C4 and K4 each
      *> hold 1234; S4 (PIC S9(4) SIGN LEADING SEPARATE, five
      *> characters) reads 12345 and keeps its four low-order digits
      *> 2345 with the sign positive. SC4 (PIC S9(4) COMP) reads the
      *> leftmost four characters of -123456, which are -123, and
      *> holds -123. CV (PIC 9(3)V99 COMP, five characters) reads
      *> 12.50 from 12.50CR and holds 12.50, as DV (DISPLAY) does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85PB5856.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  D4  PIC 9(4).
       77  C4  PIC 9(4) COMP.
       77  K4  PIC 9(4) COMP-3.
       77  S4  PIC S9(4) SIGN LEADING SEPARATE.
       77  SC4 PIC S9(4) COMP.
       77  CV  PIC 9(3)V99 COMP.
       77  DV  PIC 9(3)V99.
       01  D4-E PIC ZZZ9.
       01  C4-E PIC ZZZ9.
       01  K4-E PIC ZZZ9.
       01  S4-E PIC +9999.
       01  SC4-E PIC +9999.
       01  CV-E PIC ZZ9.99.
       01  DV-E PIC ZZ9.99.
       PROCEDURE DIVISION.
       P1.
           ACCEPT D4.
           MOVE D4 TO D4-E
           DISPLAY "D4[" D4-E "]".
           ACCEPT C4.
           MOVE C4 TO C4-E
           DISPLAY "C4[" C4-E "]".
           ACCEPT K4.
           MOVE K4 TO K4-E
           DISPLAY "K4[" K4-E "]".
           ACCEPT S4.
           MOVE S4 TO S4-E
           DISPLAY "S4[" S4-E "]".
           ACCEPT SC4.
           MOVE SC4 TO SC4-E
           DISPLAY "SC4[" SC4-E "]".
           ACCEPT CV.
           MOVE CV TO CV-E
           DISPLAY "CV[" CV-E "]".
           ACCEPT DV.
           MOVE DV TO DV-E
           DISPLAY "DV[" DV-E "]".
           EXIT PROGRAM.
       END PROGRAM G85PB5856.
      *>--- test
      *> id: g85_f12_02
      *> rules: [1985-GR-VI.6.5.4-6]
      *> accept: [85]
      *>---
      *> kb/Work PB6904: portable (review round 2, R2-1). The test uses
      *> only format 2, ACCEPT FROM DATE, DAY, DAY-OF-WEEK and TIME, so
      *> no hardware device is read: "The ACCEPT statement causes the
      *> information requested to be transferred to the data item
      *> specified by identifier-2 according to the rules for the MOVE
      *> statement" (§1985:VI.6.5.4 GR6). Each source behaves as an
      *> unsigned integer item: DATE "year of century, month of year,
      *> and day of month" (GR7), TIME "unsigned elementary numeric
      *> integer data item eight digits in length" (GR9), DAY-OF-WEEK
      *> "one digit in length" (GR10). R-SN, the signed receiver, is
      *> SIGN LEADING SEPARATE ("this character position is not a digit
      *> position", §1985:VI.5.12.4 GR6a), and it is only compared, never
      *> shown; every line DISPLAYs a literal naming an outcome.
      *> §1985:VI.6.5.4 GR6 - format 2 ACCEPT stores DATE, DAY,
      *> DAY-OF-WEEK and TIME in identifier-2 by the MOVE rules, and the
      *> four are conceptual items the program does not describe (no
      *> item of this program is named DATE, DAY, DAY-OF-WEEK or TIME).
      *> Each receiver is checked against the MOVE rule it falls under
      *> (§1985:VI.6.19.4 GR4a, GR4b, GR5; §1985:IV.4.3.6 GR1-GR3;
      *> §1985:VI.5.6.4 GR1), relative to a 9(6) DATE / 9(5) DAY /
      *> 9 DAY-OF-WEEK read in the same stable sample, so the output is
      *> the same on any day:
      *>  1 sampling (two DATE reads bracketing the rest agree);
      *>  2 X(8) <- DATE: YYMMDD left, two spaces right (a numeric store
      *>    or no space fill fails);
      *>  3 X(3) <- DATE: YYM, truncated on the right;
      *>  4 9(4) <- DATE: MMDD, high-order digits truncated (a left
      *>    truncation or a refusal fails);
      *>  5 99/99/99 <- DATE: YY/MM/DD, edited;
      *>  6 X(8) JUSTIFIED RIGHT <- DATE: two spaces, then YYMMDD;
      *>  7 group <- DAY: YYDDD then three spaces, a group move;
      *>  8 S9(3) SIGN LEADING SEPARATE <- DAY-OF-WEEK: same value,
      *>    positive sign generated;
      *>  9 9(3)V99 <- DAY-OF-WEEK: aligned by decimal point, .00;
      *> 10 X(3) <- DAY-OF-WEEK: the digit, then two spaces;
      *> 11 9(10) <- TIME: two zeros filled, the eight digits at most
      *>    23595999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1202.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-D1          PIC 9(6) VALUE 0.
       01  WS-D1-X6 REDEFINES WS-D1 PIC X(6).
       01  WS-D1-A REDEFINES WS-D1.
           05  WS-D1-YYM  PIC X(3).
           05  FILLER     PIC X(3).
       01  WS-D1-B REDEFINES WS-D1.
           05  WS-D1-YY   PIC XX.
           05  WS-D1-MM   PIC XX.
           05  WS-D1-DD   PIC XX.
       01  WS-D1-C REDEFINES WS-D1.
           05  FILLER     PIC XX.
           05  WS-D1-MMDD PIC 9(4).
       01  WS-D2          PIC 9(6) VALUE 1.
       01  WS-DY          PIC 9(5).
       01  WS-DY-X REDEFINES WS-DY PIC X(5).
       01  WS-DW          PIC 9.
       01  WS-DW-X REDEFINES WS-DW PIC X.
       01  WS-TRIES       PIC 9 VALUE 0.
       01  R-AX8          PIC X(8).
       01  R-AX8-R REDEFINES R-AX8.
           05  R-AX8-6    PIC X(6).
           05  R-AX8-2    PIC XX.
       01  R-AX3          PIC X(3).
       01  R-N4           PIC 9(4).
       01  R-NE           PIC 99/99/99.
       01  R-NE-R REDEFINES R-NE.
           05  R-NE-YY    PIC XX.
           05  R-NE-S1    PIC X.
           05  R-NE-MM    PIC XX.
           05  R-NE-S2    PIC X.
           05  R-NE-DD    PIC XX.
       01  R-JR           PIC X(8) JUSTIFIED RIGHT.
       01  R-JR-R REDEFINES R-JR.
           05  R-JR-2     PIC XX.
           05  R-JR-6     PIC X(6).
       01  R-GRP.
           05  R-G-A      PIC X(5).
           05  R-G-B      PIC X(3).
       01  R-SN           PIC S9(3) SIGN LEADING SEPARATE.
       01  R-ND           PIC 9(3)V99.
       01  R-ND-R REDEFINES R-ND.
           05  R-ND-INT   PIC 9(3).
           05  R-ND-FRC   PIC 99.
       01  R-DWX          PIC X(3).
       01  R-DWX-R REDEFINES R-DWX.
           05  R-DWX-1    PIC X.
           05  R-DWX-2    PIC XX.
       01  R-T10          PIC 9(10).
       01  R-T10-R REDEFINES R-T10.
           05  R-T10-HI   PIC 99.
           05  R-T10-LO   PIC 9(8).
       01  R-N4-E PIC ZZZ9.
       01  R-ND-E PIC ZZ9.99.
       01  R-T10-E PIC ZZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM SAMPLE-PARA
               UNTIL WS-D1 = WS-D2 OR WS-TRIES > 3.
           IF WS-D1 = WS-D2
               DISPLAY "SAMPLES STABLE"
           ELSE
               DISPLAY "SAMPLES UNSTABLE".
           IF R-AX8-6 = WS-D1-X6 AND R-AX8-2 = SPACES
               DISPLAY "ALPHANUMERIC LEFT SPACE FILL OK"
           ELSE
               DISPLAY "ALPHANUMERIC BAD [" R-AX8 "]".
           IF R-AX3 = WS-D1-YYM
               DISPLAY "ALPHANUMERIC RIGHT TRUNCATION OK"
           ELSE
               DISPLAY "ALPHANUMERIC TRUNCATION BAD [" R-AX3 "]".
           IF R-N4 = WS-D1-MMDD
               DISPLAY "NUMERIC HIGH-ORDER TRUNCATION OK"
           ELSE
               MOVE R-N4 TO R-N4-E
               DISPLAY "NUMERIC TRUNCATION BAD " R-N4-E.
           IF R-NE-YY = WS-D1-YY AND R-NE-S1 = "/"
              AND R-NE-MM = WS-D1-MM AND R-NE-S2 = "/"
              AND R-NE-DD = WS-D1-DD
               DISPLAY "NUMERIC EDITED OK"
           ELSE
               DISPLAY "NUMERIC EDITED BAD [" R-NE "]".
           IF R-JR-2 = SPACES AND R-JR-6 = WS-D1-X6
               DISPLAY "JUSTIFIED RIGHT OK"
           ELSE
               DISPLAY "JUSTIFIED RIGHT BAD [" R-JR "]".
           IF R-G-A = WS-DY-X AND R-G-B = SPACES
               DISPLAY "GROUP RECEIVER OK"
           ELSE
               DISPLAY "GROUP RECEIVER BAD [" R-GRP "]".
           IF R-SN = WS-DW AND R-SN IS POSITIVE
               DISPLAY "SIGNED RECEIVER OK"
           ELSE
               DISPLAY "SIGNED RECEIVER BAD".
           IF R-ND = WS-DW AND R-ND-INT = WS-DW AND R-ND-FRC = 0
               DISPLAY "DECIMAL ALIGNMENT OK"
           ELSE
               MOVE R-ND TO R-ND-E
               DISPLAY "DECIMAL ALIGNMENT BAD " R-ND-E.
           IF R-DWX-1 = WS-DW-X AND R-DWX-2 = SPACES
               DISPLAY "DAY-OF-WEEK ALPHANUMERIC OK"
           ELSE
               DISPLAY "DAY-OF-WEEK ALPHANUMERIC BAD [" R-DWX "]".
           IF R-T10-HI = 0 AND R-T10-LO NOT > 23595999
               DISPLAY "TIME ZERO FILL OK"
           ELSE
               MOVE R-T10 TO R-T10-E
               DISPLAY "TIME ZERO FILL BAD " R-T10-E.
           EXIT PROGRAM.
       SAMPLE-PARA.
           ADD 1 TO WS-TRIES.
           MOVE "ZZZZZZZZ" TO R-AX8.
           MOVE "ZZZZZZZZ" TO R-JR.
           MOVE "ZZZZZZZZ" TO R-GRP.
           MOVE "ZZZ" TO R-DWX.
           MOVE 999 TO R-SN R-ND.
           MOVE 9999999999 TO R-T10.
           ACCEPT WS-D1 FROM DATE.
           ACCEPT WS-DY FROM DAY.
           ACCEPT WS-DW FROM DAY-OF-WEEK.
           ACCEPT R-AX8 FROM DATE.
           ACCEPT R-AX3 FROM DATE.
           ACCEPT R-N4 FROM DATE.
           ACCEPT R-NE FROM DATE.
           ACCEPT R-JR FROM DATE.
           ACCEPT R-GRP FROM DAY.
           ACCEPT R-SN FROM DAY-OF-WEEK.
           ACCEPT R-ND FROM DAY-OF-WEEK.
           ACCEPT R-DWX FROM DAY-OF-WEEK.
           ACCEPT R-T10 FROM TIME.
           ACCEPT WS-D2 FROM DATE.
       END PROGRAM G85F1202.
      *>--- test
      *> id: g85_f12_01
      *> rules: [1985-GR-VI.6.5.4-7, 1985-GR-VI.6.5.4-8, 1985-GR-VI.6.5.4-10]
      *> accept: [85]
      *>---
      *> §1985:VI.6.5.4 GR7 - DATE is YYMMDD, an unsigned integer six
      *> digits long: into a 9(8) receiver it zero-fills two high-order
      *> digits and the low six equal a 9(6) DATE (an eight-digit DATE
      *> fails); its month is 01-12 and its day 01 to the month's length.
      *> §1985:VI.6.5.4 GR8 - DAY is YYDDD, five digits long: a 9(7)
      *> receiver zero-fills two digits; its year of century equals
      *> DATE's and its day of year equals the one computed from DATE's
      *> month and day (a DDD that is not the ordinal day fails).
      *> §1985:VI.6.5.4 GR10 - DAY-OF-WEEK is one digit, 1 = Monday ...
      *> 7 = Sunday: it equals the weekday computed from DATE (counting
      *> days from Saturday 1 January 2000; a 0 = Sunday or 1 = Sunday
      *> numbering fails). The clock is read, never pinned: every value
      *> checked is a relation, so the output is the same on any day of
      *> 2000-2099 (year of century alone gives no century). The reads
      *> are repeated until two DATE samples bracketing them agree, so a
      *> run across midnight cannot mix two days.
      *> Lines: 1 sampling; 2-3 GR7; 4-6 GR8; 7-8 GR10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1201.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-D1          PIC 9(6) VALUE 0.
       01  WS-D1-R REDEFINES WS-D1.
           05  WS-YY      PIC 99.
           05  WS-MM      PIC 99.
           05  WS-DD      PIC 99.
       01  WS-D2          PIC 9(6) VALUE 1.
       01  WS-DY          PIC 9(5).
       01  WS-DY-R REDEFINES WS-DY.
           05  WS-DY-YY   PIC 99.
           05  WS-DY-DDD  PIC 999.
       01  WS-DW          PIC 9.
       01  WS-D8          PIC 9(8).
       01  WS-D8-R REDEFINES WS-D8.
           05  WS-D8-HI   PIC 99.
           05  WS-D8-LO   PIC 9(6).
       01  WS-DY7         PIC 9(7).
       01  WS-DY7-R REDEFINES WS-DY7.
           05  WS-DY7-HI  PIC 99.
           05  WS-DY7-LO  PIC 9(5).
       01  WS-DW3         PIC 9(3).
       01  WS-TRIES       PIC 9 VALUE 0.
       01  CUM-VALUES.
           05  FILLER     PIC X(36)
               VALUE "000031059090120151181212243273304334".
       01  CUM-TABLE REDEFINES CUM-VALUES.
           05  CUM-DAYS   PIC 999 OCCURS 12 TIMES.
       01  LEN-VALUES.
           05  FILLER     PIC X(24)
               VALUE "312831303130313130313031".
       01  LEN-TABLE REDEFINES LEN-VALUES.
           05  MON-LEN    PIC 99 OCCURS 12 TIMES.
       01  WS-Q           PIC 9(4).
       01  WS-R           PIC 9.
       01  WS-LEAP        PIC 9.
       01  WS-MAXDD       PIC 99.
       01  WS-DOY         PIC 999 VALUE 0.
       01  WS-TOTAL       PIC 9(6).
       01  WS-EXPDW       PIC 9 VALUE 0.
       01  WS-D8-E PIC ZZZZZZZ9.
       01  WS-D1-E PIC ZZZZZ9.
       01  WS-DY7-E PIC ZZZZZZ9.
       01  WS-DY-E PIC ZZZZ9.
       01  WS-DOY-E PIC ZZ9.
       01  WS-DW3-E PIC ZZ9.
       01  WS-DW-E PIC X.
       01  WS-EXPDW-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM SAMPLE-PARA
               UNTIL WS-D1 = WS-D2 OR WS-TRIES > 3.
           IF WS-D1 = WS-D2
               DISPLAY "SAMPLES STABLE"
           ELSE
               DISPLAY "SAMPLES UNSTABLE".
      *    GR7: six digits, YYMMDD.
           IF WS-D8-HI = 0 AND WS-D8-LO = WS-D1
               DISPLAY "DATE IS SIX DIGITS"
           ELSE
               MOVE WS-D8 TO WS-D8-E
               DISPLAY "DATE NOT SIX DIGITS " WS-D8-E.
           DIVIDE WS-YY BY 4 GIVING WS-Q REMAINDER WS-R.
           IF WS-R = 0
               MOVE 1 TO WS-LEAP
           ELSE
               MOVE 0 TO WS-LEAP.
           IF WS-MM > 0 AND WS-MM < 13
               MOVE MON-LEN (WS-MM) TO WS-MAXDD
               IF WS-MM = 2
                   ADD WS-LEAP TO WS-MAXDD.
           IF WS-MM > 0 AND WS-MM < 13
              AND WS-DD > 0 AND WS-DD NOT > WS-MAXDD
               DISPLAY "DATE MONTH AND DAY OK"
           ELSE
               MOVE WS-D1 TO WS-D1-E
               DISPLAY "DATE MONTH AND DAY BAD " WS-D1-E.
      *    GR8: five digits, YYDDD agreeing with DATE.
           IF WS-DY7-HI = 0 AND WS-DY7-LO = WS-DY
               DISPLAY "DAY IS FIVE DIGITS"
           ELSE
               MOVE WS-DY7 TO WS-DY7-E
               DISPLAY "DAY NOT FIVE DIGITS " WS-DY7-E.
           IF WS-DY-YY = WS-YY
               DISPLAY "DAY YEAR OF CENTURY OK"
           ELSE
               MOVE WS-DY TO WS-DY-E
               DISPLAY "DAY YEAR OF CENTURY BAD " WS-DY-E.
           IF WS-MM > 0 AND WS-MM < 13
               COMPUTE WS-DOY = CUM-DAYS (WS-MM) + WS-DD
               IF WS-MM > 2
                   ADD WS-LEAP TO WS-DOY.
           IF WS-DY-DDD = WS-DOY
               DISPLAY "DAY OF YEAR OK"
           ELSE
               MOVE WS-DY TO WS-DY-E
               MOVE WS-DOY TO WS-DOY-E
               DISPLAY "DAY OF YEAR BAD " WS-DY-E " " WS-DOY-E.
      *    GR10: one digit, 1 = Monday ... 7 = Sunday.
           IF WS-DW3 = WS-DW AND WS-DW3 < 10
               DISPLAY "DAY-OF-WEEK IS ONE DIGIT"
           ELSE
               MOVE WS-DW3 TO WS-DW3-E
               DISPLAY "DAY-OF-WEEK NOT ONE DIGIT " WS-DW3-E.
           COMPUTE WS-Q = (WS-YY + 3) / 4.
           COMPUTE WS-TOTAL = WS-YY * 365 + WS-Q + WS-DOY - 1 + 5.
           DIVIDE WS-TOTAL BY 7 GIVING WS-Q REMAINDER WS-R.
           COMPUTE WS-EXPDW = WS-R + 1.
           IF WS-DW = WS-EXPDW
               DISPLAY "DAY-OF-WEEK MONDAY IS 1 OK"
           ELSE
               MOVE WS-DW TO WS-DW-E
               MOVE WS-EXPDW TO WS-EXPDW-E
               DISPLAY "DAY-OF-WEEK BAD " WS-DW-E " " WS-EXPDW-E.
           EXIT PROGRAM.
       SAMPLE-PARA.
           ADD 1 TO WS-TRIES.
           ACCEPT WS-D1 FROM DATE.
           ACCEPT WS-DY FROM DAY.
           ACCEPT WS-DW FROM DAY-OF-WEEK.
           ACCEPT WS-D8 FROM DATE.
           ACCEPT WS-DY7 FROM DAY.
           ACCEPT WS-DW3 FROM DAY-OF-WEEK.
           ACCEPT WS-D2 FROM DATE.
       END PROGRAM G85F1201.
      *>--- test
      *> id: 1985-GR-VI_6_5_4-9
      *> rules: [1985-GR-VI.6.5.4-9]
      *> accept: [85]
      *>---
      *> §1985:VI.6.5.4 GR9 (THE ACCEPT STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TIMETEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-NUM PIC 9(8).
       01  T-PARTS REDEFINES T-NUM.
           05  T-HH PIC 99.
           05  T-MM PIC 99.
           05  T-SS PIC 99.
           05  T-CC PIC 99.
       01  T-AN PIC X(10) VALUE "ZZZZZZZZZZ".
       01  T-AN-PARTS REDEFINES T-AN.
           05  T-AN-8 PIC X(8).
           05  T-AN-REST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT T-NUM FROM TIME.
           IF T-NUM IS NUMERIC AND T-NUM NOT > 23595999
              AND T-HH < 24 AND T-MM < 60 AND T-SS < 60
               DISPLAY "TIME OK"
           ELSE
               DISPLAY "TIME BAD".
           ACCEPT T-AN FROM TIME.
           IF T-AN-8 IS NUMERIC AND T-AN-REST = SPACES
               DISPLAY "EIGHT DIGITS"
           ELSE
               DISPLAY "NOT EIGHT DIGITS".
           EXIT PROGRAM.
       END PROGRAM TIMETEST.
      *>--- test
      *> id: 1985-SR-VI_6_5_3-1
      *> rules: [1985-SR-VI.6.5.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.6.5.3 SR1 (THE ACCEPT STATEMENT). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0817 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(10).
       PROCEDURE DIVISION.
       P1.
           ACCEPT X FROM NODEVICE.
           DISPLAY X.
           STOP RUN.
