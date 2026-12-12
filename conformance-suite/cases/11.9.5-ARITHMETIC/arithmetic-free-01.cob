*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1509_sum_counter_wide_native
*> rules: [GR-11.9.5.2-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1509 + PB1560 + PB1666 - a report SUM counter whose
      *> PICTURE has more than 18 digits, under ARITHMETIC IS NATIVE.
      *> The report engine carried every sum counter in a 64-bit long:
      *> the addend delegate was `() => (long)(addend)`, so a 20-digit
      *> addend wrapped modulo 2^64 (PB1509/PB1560), and the counter's
      *> capacity was clamped to the 18 digits a long holds, so a total
      *> past 9.2E18 was a FALSE size error that printed spaces (PB1666).
      *>
      *> "The number of decimal digits in the sum counter, both
      *> integral and fractional, is derived from the corresponding
      *> number of digits, excluding insertion editing characters, in
      *> the PICTURE clause of the entry containing the SUM clause."
      *>   cite.py: OK  §2023:13.18.54.4 GR1  (General rules)
      *> "The adding is consistent with the general rules of the ADD
      *> statement with the ON SIZE ERROR phrase"
      *>   cite.py: OK  §2023:13.18.54.4 GR3  (General rules)
      *> "If the associated size error indicator is set, an
      *> EC-REPORT-SUM-SIZE exception condition is set to exist and the
      *> printable item is filled with spaces."
      *>   cite.py: OK  §2023:13.18.54.4 GR4  (General rules)
      *> "It is permissible for procedure division statements to alter
      *> the content of sum counters."
      *>   cite.py: OK  §2023:13.18.54.4 GR12  (General rules)
      *> "the number of digit positions described by character-string-1
      *> shall range from 1 through 31."
      *>   cite.py: OK  §2023:13.18.40.3 SR14  (Syntax rules)
      *> "Native arithmetic is in effect when the ARITHMETIC IS NATIVE
      *> clause is specified in the OPTIONS paragraph"
      *>   cite.py: OK  §2023:8.8.1.3  (Native arithmetic)
      *>
      *> DERIVATION (two GENERATEs, then TERMINATE prints CF FINAL):
      *> S1  PIC 9(20) SUM WS-A WS-A - four additions of 6E18 into a
      *>     20-digit counter: 24000000000000000000 (fits 20 digits).
      *> S2  PIC 9(20) SUM WS-B - 2 x 12345678901234567890 =
      *>     24691357802469135780 (fits 20 digits).
      *> S3  PIC 9(29)V99 SUM WS-C - 2 x 1234567890123456789012345678.91
      *>     = 2469135780246913578024691357.82, printed as its 31 digit
      *>     positions with the point implied:
      *>     0246913578024691357802469135782.
      *> S4  PIC 9(20) SUM WS-D - the first addition stores 6E19; the
      *>     second makes 1.2E20, 21 digits: a size error, so the
      *>     indicator is set and the printable item is SPACES (GR4).
      *> CTR PIC 9(22) SUM WS-B, named: after the two GENERATEs it is
      *>     24691357802469135780; ADD 1E21 TO CTR (GR12) makes
      *>     1024691357802469135780, which DISPLAY shows and the CF
      *>     prints.
      *> Only non-blank lines are displayed, with their line number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1509N.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1509n.txt".
           SELECT CHK ASSIGN TO "pb1509n.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC 9(19) VALUE 6000000000000000000.
       01  WS-B    PIC 9(20) VALUE 12345678901234567890.
       01  WS-C    PIC 9(28)V99
                   VALUE 1234567890123456789012345678.91.
       01  WS-D    PIC 9(20) VALUE 60000000000000000000.
       01  WS-W    PIC 9(22) VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  CF-F TYPE CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  COLUMN 1  PIC 9(20) SUM WS-A WS-A.
           02  LINE PLUS 1.
               03  COLUMN 1  PIC 9(20) SUM WS-B.
           02  LINE PLUS 1.
               03  COLUMN 1  PIC 9(29)V99 SUM WS-C.
           02  LINE PLUS 1.
               03  COLUMN 1  PIC 9(20) SUM WS-D.
               03  COLUMN 22 PIC X VALUE "|".
           02  LINE PLUS 1.
               03  CTR COLUMN 1 PIC 9(22) SUM WS-B.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           GENERATE DE-1.
           ADD 1000000000000000000000 TO CTR.
           MOVE CTR TO WS-W.
           DISPLAY "CTR=" WS-W.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:31) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1509N.
*>--- test
*> id: pb116_sqrt_standard_decimal
*> rules: [GR-11.9.5.2-3, RV-15.4.1-L2.1, RV-15.84.4-1, RV-15.84.4-2, RV-15.86.4-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB116 — SQRT under ARITHMETIC IS STANDARD-DECIMAL (ISO 15.84.4 r2: "computed to 34 digits, and
      *> the result rounded to 34 digits according to the rules for standard-decimal arithmetic" — the ONE
      *> section-15 function whose standard-mode returned value the standard fixes EXACTLY; 15.4.1's
      *> implementor-defined licence yields to it), with r1's "argument-1 is not rounded" (the exact fixed-point
      *> operand enters). The defect routed SQRT to binary64 Math.Sqrt (~16 digits) through FromDouble.
      *> Hand-derived: sqrt(2) = 1.414213562373095048801688724209698 (34 digits; 35th is 0); the final transfer
      *> to the scale-30 receiver truncates (14.7 NOTE 1, no ROUNDED) -> 1.414213562373095048801688724209.
      *> STANDARD-DEVIATION(1 2 3 4): 15.86.4 r1's EAE = SQRT(VARIANCE) evaluated in SDIDI form end to end;
      *> variance = 1.25 exactly, sqrt(1.25) = 1.118033988749894848204586834365638 -> truncated at 30 ->
      *> 1.118033988749894848204586834365.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB116SQ.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V9(30).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION SQRT(2)
           IF R = 1.414213562373095048801688724209
               DISPLAY "SQRT2 OK"
           ELSE
               DISPLAY "SQRT2 BAD " R
           END-IF
           COMPUTE R = FUNCTION SQRT(1.21)
           IF R = 1.1
               DISPLAY "EXACT OK"
           ELSE
               DISPLAY "EXACT BAD " R
           END-IF
           COMPUTE R = FUNCTION STANDARD-DEVIATION(1 2 3 4)
           IF R = 1.118033988749894848204586834365
               DISPLAY "STDDEV OK"
           ELSE
               DISPLAY "STDDEV BAD " R
           END-IF
           GOBACK.
END PROGRAM PB116SQ.
*>--- test
*> id: l1_native_arith_lane_and_rounding
*> rules: [GR-11.9.5.2-4, DOC-A.1-123]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:8.8.1.3 Native arithmetic — the two halves of Annex A.1 item 123's determination that the
      *> intermediate's SIZE cannot reach (docs/CONFORMANCE.md#DOC-A.1-123). Its sibling
      *> conformance:cases/11.9.5-ARITHMETIC/l1_native_arithmetic_intermediate measures the scaled-Int128 carrier at the §2023:14.7.7
      *> rule 2a boundary, and conformance:cases/15.4.1-Numeric-and-integer-functions/pb125_factorial_native_size measures its magnitude ceiling from
      *> both sides. NEITHER touches the two sentences below, and this file exists for them.
      *>   python scripts/spec/cite.py --check 8.8.1.3 "The implementor shall specify techniques used for native
      *>   arithmetic."  ->  OK  §2023:8.8.1.3
      *>   python scripts/spec/cite.py --check 14.7.7 "Otherwise, an implementor-defined intermediate data item
      *>   is used."  ->  OK  §2023:14.7.7 GR4a
      *> No OPTIONS paragraph is written, so §2023:11.9.5.2 GR4 puts native arithmetic in effect — the mode every
      *> other program in the corpus compiles under:
      *>   python scripts/spec/cite.py --check 11.9.5.2 "it is as if the ARITHMETIC clause were specified with
      *>   the NATIVE phrase"  ->  OK  §2023:11.9.5.2 GR4
      *>
      *> ── HALF ONE: THE FLOAT LANE. Row 123: "Any expression with a floating-point operand evaluates ENTIRELY
      *> in IEEE binary64 instead." That is a lane switch, not a widening, and 2**53 is where the two lanes part
      *> company: 60559:2020's binary64 significand is 53 bits, so 2**53 + 1 = 9 007 199 254 740 993 is the
      *> smallest positive integer it cannot represent, and round-to-nearest-ties-to-even answers 2**53.
      *>   NAT53   9007199254740992 + 1 with no float operand anywhere: the scaled-Int128 intermediate is exact,
      *>           so the answer is 9007199254740993. (§2023:14.9.2.4 GR4's "enough places shall be carried so as not
      *>           to lose any significant digits" is satisfied a fortiori — the value is 16 digits.)
      *>   FLT53   ⛔ THE MEASUREMENT. The SAME expression plus `+ FZ`, where FZ is a FLOAT-LONG item holding
      *>           ZERO. Adding zero changes no value; it changes the LANE, and the answer drops to
      *>           9007199254740992. An implementation that converted only the float OPERAND and kept the exact
      *>           lane for the rest would answer ...993 here and would not be doing what row 123 documents.
      *>           This is also the leg that proves the determination is a real choice with a real cost, which
      *>           is exactly what A.1 requires an implementor to write down.
      *>
      *> ── HALF TWO: ONE ROUNDING, AT THE FINAL TRANSFER. Row 123: "a nested quotient carries up to 14 guard
      *> fraction digits and rounds once, at the final transfer". The standard's own words for the second half:
      *>   python scripts/spec/cite.py --check 14.7.7 "The ROUNDED phrase applies only to this transfer of data."
      *>   ->  OK  §2023:14.7.7 GR3   (NOTE 1 to rule 3)
      *> and the mode a bare ROUNDED carries:
      *>   python scripts/spec/cite.py --check 11.9.6.3 "If the DEFAULT ROUNDED clause is not specified, DEFAULT
      *>   ROUNDED MODE IS NEAREST-AWAY-FROM-ZERO is implied."  ->  OK  §2023:11.9.6.3 GR2
      *> ONE / THR is NESTED (the multiplication consumes it), so it is not the transfer and it must NOT round:
      *> it truncates at the receiver's scale plus guard digits, and the receiver's ROUNDED then applies ONCE to
      *> the whole expression's value.
      *>   TRUNC   no ROUNDED phrase: the quotient's guard digits are all 3s, the product's all 9s, and the
      *>           transfer TRUNCATES to five fraction digits — 0.99999, imaged as 099999 by the V.
      *>   ROUND1  ⛔ THE MEASUREMENT. The same expression WITH ROUNDED. The value reaching the transfer is
      *>           0.999… to well past five places, so NEAREST-AWAY-FROM-ZERO carries it to 1.00000 — imaged as
      *>           100000. An implementation that applied the receiver's rounding to the NESTED quotient instead
      *>           would round 1/3 to 0.33333, multiply by 3 to 0.99999, and answer 099999 for BOTH lines: the
      *>           two legs would be indistinguishable, which is why they are written as a pair.
      *>           (Any guard width at all, and any rounding mode other than truncation, gives 100000 — the leg
      *>           measures WHERE the rounding happens, not how many guard digits there are.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NATLNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N16 PIC 9(16).
       01 FZ  USAGE FLOAT-LONG VALUE 0.
       01 ONE PIC 9 VALUE 1.
       01 THR PIC 9 VALUE 3.
       01 Q   PIC 9V9(5).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N16 = 9007199254740992 + 1
           DISPLAY "NAT53=" N16
           COMPUTE N16 = 9007199254740992 + 1 + FZ
           DISPLAY "FLT53=" N16
           COMPUTE Q = ONE / THR * THR
           DISPLAY "TRUNC=" Q
           COMPUTE Q ROUNDED = ONE / THR * THR
           DISPLAY "ROUND1=" Q
           GOBACK.
END PROGRAM L1NATLNE.
