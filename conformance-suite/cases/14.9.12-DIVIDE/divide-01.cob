      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb2144-divide-by-rounded-giving
      *> rules: [FMT-14.9.12.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2144 - the TO / FROM / BY / INTO operand of ADD, SUBTRACT, MULTIPLY and DIVIDE is
      *> one grammar rule (arithmeticPhraseOperand), so every shape a format does not print reaches
      *> the binder and draws the one named refusal, COBOL1689, at every verb.
      *> DIVIDE Format 3's BY operand is a sending operand and takes no rounded-phrase. Before the fix
      *> this was a parse error (COBOL2269).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 6.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A BY B ROUNDED GIVING C
           STOP RUN.
      *>--- test
      *> id: pb2144-divide-by-two-giving
      *> rules: [FMT-14.9.12.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2144 - the TO / FROM / BY / INTO operand of ADD, SUBTRACT, MULTIPLY and DIVIDE is
      *> one grammar rule (arithmeticPhraseOperand), so every shape a format does not print reaches
      *> the binder and draws the one named refusal, COBOL1689, at every verb.
      *> DIVIDE Format 3 prints ONE `BY {identifier-1 | literal-1}`; two BY operands are a format
      *> violation. Before the fix this was a parse error (COBOL2269).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 6.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A BY 2 3 GIVING C
           STOP RUN.
      *>--- test
      *> id: pb2144-divide-by-two-remainder
      *> rules: [FMT-14.9.12.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2144 - the TO / FROM / BY / INTO operand of ADD, SUBTRACT, MULTIPLY and DIVIDE is
      *> one grammar rule (arithmeticPhraseOperand), so every shape a format does not print reaches
      *> the binder and draws the one named refusal, COBOL1689, at every verb.
      *> DIVIDE Format 5 prints ONE `BY {identifier-1 | literal-1}`; two BY operands are a format
      *> violation. Before the fix this was a parse error (COBOL2269).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 6.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A BY B 3 GIVING D REMAINDER E
           STOP RUN.
      *>--- test
      *> id: pb2144-divide-into-rounded-remainder
      *> rules: [FMT-14.9.12.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2144 - the TO / FROM / BY / INTO operand of ADD, SUBTRACT, MULTIPLY and DIVIDE is
      *> one grammar rule (arithmeticPhraseOperand), so every shape a format does not print reaches
      *> the binder and draws the one named refusal, COBOL1689, at every verb.
      *> DIVIDE Format 4's INTO operand takes no rounded-phrase. Before the fix the REMAINDER arm
      *> skipped the check and this COMPILED CLEAN, the ROUNDED silently dropped.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 6.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A INTO B ROUNDED GIVING D REMAINDER E
           STOP RUN.
      *>--- test
      *> id: pb2144-divide-into-two-giving
      *> rules: [FMT-14.9.12.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2144 - the TO / FROM / BY / INTO operand of ADD, SUBTRACT, MULTIPLY and DIVIDE is
      *> one grammar rule (arithmeticPhraseOperand), so every shape a format does not print reaches
      *> the binder and draws the one named refusal, COBOL1689, at every verb.
      *> DIVIDE Format 2 prints ONE `INTO {identifier-2 | literal-2}`; two INTO operands are a format
      *> violation. Before the fix this was a parse error (COBOL2269).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 6.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A INTO 2 3 GIVING C
           STOP RUN.
      *>--- test
      *> id: pb2144-divide-into-two-remainder
      *> rules: [FMT-14.9.12.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2144 - the TO / FROM / BY / INTO operand of ADD, SUBTRACT, MULTIPLY and DIVIDE is
      *> one grammar rule (arithmeticPhraseOperand), so every shape a format does not print reaches
      *> the binder and draws the one named refusal, COBOL1689, at every verb.
      *> DIVIDE Format 4 prints ONE `INTO {identifier-2 | literal-2}`. Before the fix the REMAINDER arm
      *> bound the whole INTO phrase and this COMPILED CLEAN, the second operand silently dropped.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 6.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A INTO B C GIVING D REMAINDER E
           STOP RUN.
      *>--- test
      *> id: pb2144_divide_phrase_sending_operands
      *> rules: [FMT-14.9.12.2, GR-14.9.12.4-1, GR-14.9.12.4-7, GR-14.9.12.4-2]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB2144 - the INTO and BY operand of every DIVIDE GIVING format is ONE sending
      *> {identifier | literal} (ISO 14.9.12.2 Formats 2-5), parsed by the one arithmeticPhraseOperand
      *> rule the four arithmetic verbs share. This pins the legal shapes of Formats 2-5 with literal
      *> and identifier operands, the REMAINDER formats' operand among them (that arm used to bind
      *> the whole INTO phrase, so a second operand or a ROUNDED compiled clean; the refusals are
      *> the pb2144-divide-* tests).
      *> ISO 14.9.12.4 GR1: "the quotient is the result of dividing the dividend by the divisor"
      *> (cite.py --check 14.9.12.4 -> OK, General rules 1). GR6c: the subsidiary quotient is
      *> "derived from the quotient by truncation of digits at the least significant end" (OK,
      *> General rules 6). GR7: "the remainder is the result of multiplying the subsidiary quotient
      *> and the divisor and subtracting the product from the dividend" (OK, General rules 7).
      *> 14.7.4.1: without ROUNDED, "truncation is relative to the size provided for the resultant
      *> identifier" (OK).
      *> DERIVED BEFORE MEASURING (Q and R are PIC 9(4), so every value prints as four digits):
      *>   DIVIDE 7 INTO 23 GIVING Q REMAINDER R (Format 4): 23 / 7 = 3.28..., Q = 3,
      *>     R = 23 - 3 x 7 = 2                                   ->    3    2
      *>   DIVIDE 23 BY 7 GIVING Q REMAINDER R (Format 5): the same division ->    3    2
      *>   DIVIDE Y INTO X GIVING Q REMAINDER R, X = 23, Y = 5: 23 / 5 = 4.6, Q = 4,
      *>     R = 23 - 4 x 5 = 3                                   ->    4    3
      *>   DIVIDE X BY Y GIVING Q REMAINDER R: the same division ->    4    3
      *>   DIVIDE 4 INTO X GIVING Q (Format 2): 23 / 4 = 5.75, truncated -> 5
      *>   DIVIDE X BY 2 GIVING Q (Format 3): 23 / 2 = 11.5, truncated   -> 11
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC 9(4).
       01 R PIC 9(4).
       01 X PIC 9(4) VALUE 23.
       01 Y PIC 9(4) VALUE 5.
       01  Q-E PIC ZZZ9.
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 7 INTO 23 GIVING Q REMAINDER R
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY Q-E " " R-E
           DIVIDE 23 BY 7 GIVING Q REMAINDER R
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY Q-E " " R-E
           DIVIDE Y INTO X GIVING Q REMAINDER R
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY Q-E " " R-E
           DIVIDE X BY Y GIVING Q REMAINDER R
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY Q-E " " R-E
           DIVIDE 4 INTO X GIVING Q
           MOVE Q TO Q-E
           DISPLAY Q-E
           DIVIDE X BY 2 GIVING Q
           MOVE Q TO Q-E
           DISPLAY Q-E
           EXIT PROGRAM.
       END PROGRAM PB2144P.
      *>--- test
      *> id: l1_divide_quotient_remainder_native
      *> rules: [GR-14.9.12.4-1, GR-14.9.12.4-7]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.12.4 GR1 — "When native arithmetic is in effect, the quotient is the result of dividing
      *> the dividend by the divisor."
      *> (cite.py --check 14.9.12.4 "When native arithmetic is in effect, the quotient is the result of
      *> dividing the dividend by the divisor" -> OK, §2023:14.9.12.4 General rules 1.)
      *> ISO §2023:14.9.12.4 GR7 — "When native arithmetic is in effect, the remainder is the result of
      *> multiplying the subsidiary quotient and the divisor and subtracting the product from the
      *> dividend."
      *> (cite.py --check 14.9.12.4 "the remainder is the result of multiplying the subsidiary quotient and
      *> the divisor and subtracting the product from the dividend" -> OK, §2023:14.9.12.4 General rules 7.)
      *>
      *> DERIVED BEFORE MEASURING. GR2 fixes dividend and divisor; GR6c defines the subsidiary quotient as
      *> "derived from THE QUOTIENT by truncation of digits at the least significant end", with the same
      *> number of digits and the same decimal point location as identifier-3; §2023:14.7.7 GR3 NOTE 1
      *> confines ROUNDED to the final TRANSFER. Each line is hand-derived from those rules alone.
      *>   A= 3.333  10 / 3 = 3.33333…, truncated at PIC 9V999's three fraction digits -> 3.333.
      *>   B=13    100 / 8 = 12.5 exactly; ROUNDED with no MODE is nearest-away-from-zero -> 13
      *>           (truncation would give 12, which is what a receiver-mode mix-up prints).
      *>   C= 14   2   100 / 7 = 14.2857…; identifier-3 PIC 9(3) takes 014, the subsidiary quotient is 14,
      *>           remainder = 100 − 14 × 7 = 2.
      *>   D= 3.33  0.01   10 / 3 with PIC 9V99 receivers: quotient 3.33, subsidiary quotient 3.33,
      *>           remainder = 10 − 3.33 × 3 = 10 − 9.99 = 0.01 (each shown through an edited item
      *>           that inserts the point: 3.33 and 0.01).
      *>   E= 6.7  0.20    ⛔ THE DISCRIMINATOR FOR GR6c/GR7. 20 / 3 = 6.66666…; identifier-3 is PIC 9V9 with
      *>           ROUNDED, so the STORED quotient is 6.7 — but the subsidiary quotient is derived from
      *>           the QUOTIENT by TRUNCATION, i.e. 6.6, so the remainder is 20 − 6.6 × 3 = 0.20. An
      *>           implementation that back-multiplied the ROUNDED stored value would compute
      *>           20 − 6.7 × 3 = −0.10 and print 0.10 into the unsigned receiver.
      *>   F=SIZEERR 777   §2023:14.7.5 case 2 — division by zero raises the size error condition; with the ON
      *>           SIZE ERROR phrase present, identifier-3 is left with its previous content (777).
      *>
      *> THE RULE'S THIRD MODE IS NOT SILENTLY SKIPPED. Both GR1 and GR7 name standard-decimal AND
      *> standard-binary arithmetic. The standard-decimal clause is pinned by the twin
      *> conformance:cases/14.9.12-DIVIDE/l1_divide_quotient_remainder_standard_decimal (the same six statements, the same
      *> derived values, under ARITHMETIC IS STANDARD-DECIMAL); the standard-binary clause is refused by
      *> name — conformance:cases/14.9.12-DIVIDE/l1-divide-arithmetic-standard-binary — under the §2023:4.2.6
      *> processor-dependence decline recorded in docs/CONFORMANCE.md §2 row 2, so that clause is
      *> UNREACHABLE rather than unverified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DIVN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-QA PIC 9V999.
       01 W-QB PIC 9(2).
       01 W-QC PIC 9(3).
       01 W-RC PIC 9(3).
       01 W-QD PIC 9V99.
       01 W-RD PIC 9V99.
       01 W-QE PIC 9V9.
       01 W-RE PIC 9V99.
       01 W-QF PIC 9(3) VALUE 777.
       01 W-ZZ PIC 9 VALUE 0.
       01  W-QA-E PIC Z9.999.
       01  W-QB-E PIC Z9.
       01  W-QC-E PIC ZZ9.
       01  W-RC-E PIC ZZ9.
       01  W-QD-E PIC Z9.99.
       01  W-RD-E PIC Z9.99.
       01  W-QE-E PIC Z9.9.
       01  W-RE-E PIC Z9.99.
       01  W-QF-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 3 INTO 10 GIVING W-QA
           MOVE W-QA TO W-QA-E
           DISPLAY "A=" W-QA-E
           DIVIDE 8 INTO 100 GIVING W-QB ROUNDED
           MOVE W-QB TO W-QB-E
           DISPLAY "B=" W-QB-E
           DIVIDE 7 INTO 100 GIVING W-QC REMAINDER W-RC
           MOVE W-QC TO W-QC-E
           MOVE W-RC TO W-RC-E
           DISPLAY "C=" W-QC-E " " W-RC-E
           DIVIDE 3 INTO 10 GIVING W-QD REMAINDER W-RD
           MOVE W-QD TO W-QD-E
           MOVE W-RD TO W-RD-E
           DISPLAY "D=" W-QD-E " " W-RD-E
           DIVIDE 3 INTO 20 GIVING W-QE ROUNDED REMAINDER W-RE
           MOVE W-QE TO W-QE-E
           MOVE W-RE TO W-RE-E
           DISPLAY "E=" W-QE-E " " W-RE-E
           DIVIDE W-ZZ INTO 5 GIVING W-QF
               ON SIZE ERROR
               MOVE W-QF TO W-QF-E
               DISPLAY "F=SIZEERR " W-QF-E
           END-DIVIDE
           EXIT PROGRAM.
       END PROGRAM L1DIVN.
      *>--- test
      *> id: pb4702_remainder_dividend_past_the_wide_form_85
      *> rules: [GR-14.9.12.4-6]
      *>---
      *> kb/Work PB4702: the remainder of
      *> pb4702_remainder_dividend_past_the_wide_form is witnessed with
      *> FUNCTION ABS and items of 19 digits and more, which COBOL-2002
      *> introduced, so under --std 85 the program is refused at the
      *> function and the lane is never reached there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4702REM85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(18) VALUE 999999999999999999.
       01 Q    PIC 9(3)V9(8).
       01 R2   PIC 9(3)V9(8).
       PROCEDURE DIVISION.
           DIVIDE FUNCTION ABS (A + 7) BY FUNCTION ABS (A)
               GIVING Q REMAINDER R2.
           STOP RUN.
       END PROGRAM PB4702REM85.
      *>--- test
      *> id: pb5182-unsigned-quotient-remainder-signed-subsidiary
      *> rules: [GR-14.9.12.4-6]
      *> accept: [2002, 2014, 2023]
      *>---
      *> §2023:14.9.12.4 GR6c (§2002:14.8.11.3 GR6c): "a subsidiary quotient is developed that is
      *> signed and derived from the quotient by truncation of digits at the
      *> least significant end and that has the same number of digits and the
      *> same decimal point location as the data item referenced by
      *> identifier-3." From 2002 the remainder no longer depends on whether
      *> identifier-3 has a sign (§2002:F.1: "The new rules yield
      *> the same value for the remainder regardless of the presence or
      *> absence of a sign in the receiving operand for the quotient"), so
      *> -11 / 3 gives remainder -11 - (-3 x 3) = -2 for every receiver, and
      *> into PIC 9V9 the signed subsidiary -3.6 gives -11 + 10.8 = -0.2,
      *> truncated to 0 in PIC S99. The 1985 test of the same statements
      *> (pb5182-unsigned-quotient-remainder-1985) has -20 and -21.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5182B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DVD     PIC S99 VALUE -11.
       01  QU      PIC 9.
       01  QR      PIC 9.
       01  QE      PIC Z9.
       01  QS      PIC S9.
       01  QM      PIC -9.
       01  QD      PIC 9V9.
       01  RM      PIC S99.
       01  NQ      PIC S9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE DVD BY 3 GIVING QU REMAINDER RM.
           IF QU = 3 AND RM = -2
               DISPLAY "U OK"
           ELSE
               DISPLAY "U BAD"
           END-IF.
           DIVIDE DVD BY 3 GIVING QR ROUNDED REMAINDER RM.
           IF QR = 4 AND RM = -2
               DISPLAY "UR OK"
           ELSE
               DISPLAY "UR BAD"
           END-IF.
           DIVIDE DVD BY 3 GIVING QE REMAINDER RM.
           MOVE QE TO NQ
           IF NQ = 3 AND RM = -2
               DISPLAY "E OK"
           ELSE
               DISPLAY "E BAD"
           END-IF.
           DIVIDE DVD BY 3 GIVING QS REMAINDER RM.
           IF QS = -3 AND RM = -2
               DISPLAY "S OK"
           ELSE
               DISPLAY "S BAD"
           END-IF.
           DIVIDE DVD BY 3 GIVING QM REMAINDER RM.
           MOVE QM TO NQ
           IF NQ = -3 AND RM = -2
               DISPLAY "M OK"
           ELSE
               DISPLAY "M BAD"
           END-IF.
           DIVIDE DVD BY 3 GIVING QD REMAINDER RM.
           IF QD = 3.6 AND RM = 0
               DISPLAY "D OK"
           ELSE
               DISPLAY "D BAD"
           END-IF.
           GOBACK.
       END PROGRAM PB5182B.
      *>--- test
      *> id: pb3975_remainder_after_quotient_size_error
      *> rules: [GR-14.9.12.4-6, GR-14.7.5-L3.4, DOC-A.1-70]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> PB3975 - DIVIDE ... GIVING identifier-3 REMAINDER identifier-4
      *> when the QUOTIENT meets a size error, native arithmetic.
      *>
      *> ISO 14.9.12.4 rule 6 c) stores the remainder "If the size
      *> error condition is not raised". With an ON SIZE ERROR phrase
      *> the condition is the phrase's (14.7.5) and identifier-4 keeps
      *> its value: ISO decides, row S1. With checking not enabled and
      *> no SIZE ERROR phrase, 14.7.5 sends the condition to
      *> 14.6.13.1.3, whose item 8 leaves "how any receiving operands
      *> are affected" to the implementor. So CLAUDE.md rule 1 follows
      *> GnuCOBOL 3.2, CONFORMANCE.md DOC-A.1-70: the remainder is
      *> STORED, formed (rule 7) from the quotient truncated at
      *> identifier-3's decimal point location with every integer
      *> digit kept (libcob cob_div_quotient); the quotient itself
      *> stores its low-order digits. A statement with ONLY a NOT ON
      *> SIZE ERROR phrase keeps every receiver of the size error, as
      *> the ON phrase does (kb/Work PB3989, DOC-A.1-70), so its
      *> remainder is the phrase's too: unchanged, row N1.
      *> The no-phrase rules are 2002 and later (GR-14.7.5-L3.x).
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THAT DETERMINATION, never
      *> read off a run. F is "-" before each statement and "N" or "S"
      *> afterwards only if that phrase ran.
      *>
      *> P1: 1000 / 4 = 250, past PIC 99: A gets 50; 1000 - 250 * 4 = 0.
      *> P2: 1003 / 4 = 250.75, truncated 250: B gets 50; the remainder
      *> is 1003 - 250 * 4 = 3, never 1003 - 50 * 4 = 803.
      *> P3: -1003 / 4 = -250.75, truncated toward zero -250: SB gets
      *> -50; -1003 - (-250 * 4) = -3.
      *> P4: 1000.5 / 7 = 142.92..., truncated at scale 1 142.9: Q1 gets
      *> 2.9; 1000.5 - 142.9 * 7 = 1000.5 - 1000.3 = 0.20.
      *> P5: a FLOAT-LONG dividend 1003 (exact in binary64), the same
      *> division as P2: QF gets 50, RQ = 3.
      *> P6: 333 / 1 = 333 into PIC 9: Q6 gets 3; 333 - 333 * 1 = 0.
      *> N1: NOT ON SIZE ERROR alone, 1003 / 4: C keeps 11, RC keeps
      *> 777, and the NOT imperative is skipped, F=-.
      *> S1: ON SIZE ERROR, 1003 / 4: D keeps 11, RX keeps 777, F=S.
      *> (GnuCOBOL 3.2 prints R=003 on both N1 and S1, against rule
      *> 6 c) on S1: ISO decides S1, and N1 takes S1's disposition.)
      *> B1: 1003 / 3 = 334.33..., truncated 334, into a BINARY-CHAR
      *> UNSIGNED (container 0 to 255) with no phrase: 334 - 256 = 78;
      *> 1003 - 334 * 3 = 1.
      *> B2: the same with NOT ON SIZE ERROR alone: QN keeps 7 and RN
      *> keeps 777 (every usage alike, kb/Work PB3989), F=-.
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3975NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A     PIC 99 VALUE 11.
       01 R     PIC 9 VALUE 7.
       01 B     PIC 99 VALUE 11.
       01 R3    PIC 999 VALUE 777.
       01 SB    PIC S99 VALUE 11.
       01 SR    PIC S999 VALUE 777.
       01 SBE   PIC -99.
       01 SRE   PIC -999.
       01 Q1    PIC 9V9 VALUE 1.1.
       01 R1    PIC 9V99 VALUE 7.77.
       01 Q1E   PIC 9.9.
       01 R1E   PIC 9.99.
       01 FL    USAGE FLOAT-LONG.
       01 QF    PIC 99 VALUE 11.
       01 RQ    PIC 999 VALUE 777.
       01 Q6    PIC 9 VALUE 7.
       01 R6    PIC 99 VALUE 77.
       01 C     PIC 99 VALUE 11.
       01 RC    PIC 999 VALUE 777.
       01 D     PIC 99 VALUE 11.
       01 RX    PIC 999 VALUE 777.
       01 QB    USAGE BINARY-CHAR UNSIGNED VALUE 7.
       01 RB    PIC 999 VALUE 777.
       01 QN    USAGE BINARY-CHAR UNSIGNED VALUE 7.
       01 RN    PIC 999 VALUE 777.
       01 QBD   PIC 999.
       01 F     PIC X VALUE "-".
       PROCEDURE DIVISION.
           DIVIDE 1000 BY 4 GIVING A REMAINDER R.
           DISPLAY "P1 A=" A " R=" R.
           DIVIDE 1003 BY 4 GIVING B REMAINDER R3.
           DISPLAY "P2 B=" B " R=" R3.
           DIVIDE -1003 BY 4 GIVING SB REMAINDER SR.
           MOVE SB TO SBE.
           MOVE SR TO SRE.
           DISPLAY "P3 SB=" SBE " SR=" SRE.
           DIVIDE 7 INTO 1000.5 GIVING Q1 REMAINDER R1.
           MOVE Q1 TO Q1E.
           MOVE R1 TO R1E.
           DISPLAY "P4 Q1=" Q1E " R1=" R1E.
           MOVE 1003 TO FL.
           DIVIDE FL BY 4 GIVING QF REMAINDER RQ.
           DISPLAY "P5 QF=" QF " R=" RQ.
           DIVIDE 333 BY 1 GIVING Q6 REMAINDER R6.
           DISPLAY "P6 Q6=" Q6 " R6=" R6.
           MOVE "-" TO F.
           DIVIDE 1003 BY 4 GIVING C REMAINDER RC
               NOT ON SIZE ERROR MOVE "N" TO F
           END-DIVIDE.
           DISPLAY "N1 C=" C " R=" RC " F=" F.
           MOVE "-" TO F.
           DIVIDE 1003 BY 4 GIVING D REMAINDER RX
               ON SIZE ERROR MOVE "S" TO F
           END-DIVIDE.
           DISPLAY "S1 D=" D " R=" RX " F=" F.
           DIVIDE 1003 BY 3 GIVING QB REMAINDER RB.
           MOVE QB TO QBD.
           DISPLAY "B1 Q=" QBD " R=" RB.
           MOVE "-" TO F.
           DIVIDE 1003 BY 3 GIVING QN REMAINDER RN
               NOT ON SIZE ERROR MOVE "N" TO F
           END-DIVIDE.
           MOVE QN TO QBD.
           DISPLAY "B2 Q=" QBD " R=" RN " F=" F.
           GOBACK.
       END PROGRAM PB3975NATIVE.
      *>--- test
      *> id: pb4640_remainder_after_quotient_past_34_digits_85
      *> rules: [GR-14.9.12.4-6, GR-14.9.12.4-7]
      *>---
      *> kb/Work PB4640: the program of
      *> pb4640_remainder_after_quotient_past_34_digits needs the
      *> intrinsic function ABS, which COBOL-2002 introduced (ISO
      *> 15.4.1); below it the program is refused at the function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4640REMQUOT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(18) VALUE 999999999999999.
       01 Q    PIC S9(18).
       01 R    PIC S9(18).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE FUNCTION ABS (A * A * A + 4321) BY 1000
               GIVING Q REMAINDER R
           STOP RUN.
