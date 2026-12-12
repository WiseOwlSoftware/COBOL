*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb658_numval_category_positions
*> rules: [AR-15.67.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB658 -- the admit side of the CATEGORY-worded string arguments.
      *> NUMVAL (ISO 15.67.3 r1, "an alphanumeric or national ... data item", category by 8.5.2.1's closing
      *> sentence) admits an item of category ALPHANUMERIC: a PIC X item, an alphanumeric GROUP (8.5.2.3 3)), and a
      *> REFERENCE-MODIFIED view of a numeric-edited item, which 8.4.3.3.4 GR6 makes an elementary item of category
      *> alphanumeric whatever the underlying item was. TEST-NUMVAL (15.93.3 r1) is CLASS-worded, "a data item of
      *> class alphanumeric or national", so Table 2's class alphanumeric admits the numeric-edited item itself.
      *> ED holds " 25"; GRP holds " 7   "; WX holds "  12  ". The expected NUMVAL values are those digits.
      *> The reject side is conformance:cases/15.67.3-Argument-rules/pb658-numval-numeric-edited-argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB658POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED  PIC ZZ9.
       01 GRP.
          05 G1 PIC X(3) VALUE " 7 ".
          05 G2 PIC X(3) VALUE SPACES.
       01 WX  PIC X(6) VALUE "  12  ".
       01 R   PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 25 TO ED
           COMPUTE R = FUNCTION NUMVAL(ED(1:3))
           DISPLAY "REFMOD " R
           COMPUTE R = FUNCTION TEST-NUMVAL(ED)
           DISPLAY "TEST " R
           COMPUTE R = FUNCTION NUMVAL(GRP)
           DISPLAY "GRP " R
           COMPUTE R = FUNCTION NUMVAL(WX)
           DISPLAY "PICX " R
           GOBACK.
       END PROGRAM PB658POS.
*>--- test
*> id: pb60_numval_one_scan
*> rules: [AR-15.67.3-1, AR-15.67.3-2, RV-15.67.4-1, RV-15.67.4-2, AR-15.68.3-4, RV-15.68.4-1, RV-15.68.4-2, RV-15.68.4-3, AR-15.69.3-1, AR-15.69.3-5, RV-15.93.4-1, RV-15.95.4-1, FMT-15.68.2, FMT-15.95.2, DOC-A.1-92]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> PB60 - the NUMVAL family's ONE-SCAN discipline: each family's TEST- validator and value function
      *> are projections of one positional format scan, so they can never disagree about what conforms.
      *> RC/DC: 15.68.4 r1/r3 - a currency letter shared with CR/DB ("R"/"D") is consumed at its ONE r4a
      *>        position, and the trailing CR/DB still negates: -123.45. The old unanchored Replace ate the
      *>        R of CR and valued a CONFORMING string as 0 while TEST-NUMVAL-C certified it good.
      *> SG/GP: control rows - sign-before-currency and grouping separators still value exactly.
      *> MD:    a currency where r4a forbids it (mid-digits) raises EC; checking off -> the 15.3 default 0.
      *> TB/TT: 15.67.3 r2 - the ignorable character is the SPACE only; a TAB-led argument is malformed
      *>        (EC default 0) and TEST-NUMVAL reports position 1 - the two projections agree.
      *> MM/TM: "-12-" conforms to NEITHER 15.67.3 r1 format (the formats are alternatives, never a
      *>        toggle) - EC default 0, TEST-NUMVAL position 4. 15.67.4 r2's containment sign holds by
      *>        construction on the conforming forms: TS ("12.5-") and CV ("12.5CR") value -12.5.
      *> ES/ET: 15.69.3 r5's except-clause - a space between significand digits is ILLEGAL (EC default 0,
      *>        TEST-NUMVAL-F position 3); LG (" - 35E+0 ") holds every LEGAL space placement at once.
      *> CM/MV/EQ: 15.68.4 r1 carries no channel qualification - COMPUTE, MOVE (the sender renders under the
      *>        RECEIVER's scale, MoveEmitter#SenderContext) and a relation (each side renders knowing the
      *>        OTHER side's static scale) all see 0.123456789. Before the threading, MOVE stored
      *>        0.123456000 and the relation agreed with the truncated value - four channels, three answers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB60ONESCAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XTAB PIC X(4) VALUE X"09313233".
       01 WS-A9 PIC X(14) VALUE "$0.123456789".
       01 WS-R9 PIC S9(4)V9(9).
       01 WS-E9 PIC -(4)9.9(9).
       01 R    PIC S9(12)V99.
       01 RE   PIC -(12)9.99.
       01 F    PIC S9(9)V9(6).
       01 FE   PIC -(9)9.9(6).
       01 T    PIC S9(4).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION NUMVAL-C("R123.45CR", "R").
           MOVE R TO RE.
           DISPLAY "RC=" RE.
           COMPUTE R = FUNCTION NUMVAL-C("D123.45DB", "D").
           MOVE R TO RE.
           DISPLAY "DC=" RE.
           COMPUTE R = FUNCTION NUMVAL-C("- $ 890.05", "$").
           MOVE R TO RE.
           DISPLAY "SG=" RE.
           COMPUTE R = FUNCTION NUMVAL-C("$1,234.56", "$").
           MOVE R TO RE.
           DISPLAY "GP=" RE.
           COMPUTE R = FUNCTION NUMVAL-C("1$234.56", "$").
           MOVE R TO RE.
           DISPLAY "MD=" RE.
           COMPUTE F = FUNCTION NUMVAL(XTAB).
           MOVE F TO FE.
           DISPLAY "TB=" FE.
           COMPUTE T = FUNCTION TEST-NUMVAL(XTAB).
           DISPLAY "TT=" T.
           COMPUTE F = FUNCTION NUMVAL("-12-").
           MOVE F TO FE.
           DISPLAY "MM=" FE.
           COMPUTE T = FUNCTION TEST-NUMVAL("-12-").
           DISPLAY "TM=" T.
           COMPUTE F = FUNCTION NUMVAL("12.5-").
           MOVE F TO FE.
           DISPLAY "TS=" FE.
           COMPUTE F = FUNCTION NUMVAL("12.5CR").
           MOVE F TO FE.
           DISPLAY "CV=" FE.
           COMPUTE F = FUNCTION NUMVAL-F("1 2").
           MOVE F TO FE.
           DISPLAY "ES=" FE.
           COMPUTE T = FUNCTION TEST-NUMVAL-F("1 2").
           DISPLAY "ET=" T.
           COMPUTE F = FUNCTION NUMVAL-F(" - 35E+0 ").
           MOVE F TO FE.
           DISPLAY "LG=" FE.
           COMPUTE WS-R9 = FUNCTION NUMVAL-C(WS-A9, "$").
           MOVE WS-R9 TO WS-E9.
           DISPLAY "CM=" WS-E9.
           MOVE FUNCTION NUMVAL-C(WS-A9, "$") TO WS-R9.
           MOVE WS-R9 TO WS-E9.
           DISPLAY "MV=" WS-E9.
           IF FUNCTION NUMVAL-C(WS-A9, "$") = 0.123456789
               DISPLAY "EQ=YES"
           ELSE
               DISPLAY "EQ=NO"
           END-IF.
           GOBACK.
       END PROGRAM PB60ONESCAN.
*>--- test
*> id: pb658-numval-numeric-edited-argument
*> rules: [AR-15.67.3-1, AR-15.68.3-1, AR-15.69.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.67.3 AR1: "Argument-1 shall be an alphanumeric or national literal or an alphanumeric or
      *> national data item whose content has one of the following two formats" (cite.py --check 15.67.3
      *> "Argument-1 shall be an alphanumeric or national literal or an alphanumeric or national data item"
      *> -> OK, §2023:15.67.3 AR1).
      *>
      *> THE WORDING IS CATEGORY, NOT CLASS. §2023:8.5.2.1's closing sentence: "Use of the name of a data class or
      *> data category in the rules of COBOL refers to the category unless class is specifically indicated"
      *> (cite.py --check 8.5.2.1 OK), and §2023:8.5.2.3 GR4 names the item it lists - an elementary item described as
      *> alphanumeric by its PICTURE - "an alphanumeric data item" (cite.py --check 8.5.2.3 "Such an item is
      *> referred to as an alphanumeric data item" -> OK). A PIC ZZ9 item is category NUMERIC-EDITED: Table 2 puts
      *> it in class alphanumeric, but r1 does not say class (TEST-NUMVAL's §2023:15.93.3 AR1 does: "a data item of
      *> class alphanumeric or national", and l1_test_numval_f_class_screen pins the admission there).
      *>
      *> kb/Work PB658: the generic string screen ADMITTED a numeric-edited item while a bespoke binder arm
      *> rejected it for NUMVAL-C alone, so NUMVAL and NUMVAL-F (the same category wording) screened only the
      *> class. One mechanism now owns it: the CharacterCategory predicate on the schema row.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB658NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZ9.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           MOVE 25 TO ED
           COMPUTE R = FUNCTION NUMVAL(ED)
           STOP RUN.
*>--- test
*> id: pb33_numval_family_digit_cap
*> rules: [AR-15.67.3-3, AR-15.68.3-6, AR-15.69.3-2, RV-15.93.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> THE NUMVAL-FAMILY DIGIT CAP BINDS THE VALUE PRODUCERS, NOT ONLY THE VALIDATORS.
      *> 15.67.3 rules 3-4 (NUMVAL), 15.68.3 rules 6-7 (NUMVAL-C) and 15.69.3 rules 2-3 (NUMVAL-F) cap
      *> argument-1 at 31 digits under native arithmetic and 34 under standard-decimal. NUMVAL-F caps the
      *> digits of the SIGNIFICAND, not of the whole literal.
      *>
      *> ⛔ THIS GOLDEN EXISTS BECAUSE THE THREE VALIDATORS ENFORCED THE CAP AND THE THREE VALUE PRODUCERS DID
      *> NOT (fix-queue PB33 + PB34) - the same validating-twin-fixed asymmetry as PB32's MOD, three times over.
      *> MEASURED before the fix, with a 34-digit argument under >>TURN EC-ARGUMENT-FUNCTION CHECKING ON:
      *>     TEST-NUMVAL(34)   -> 32   TEST-NUMVAL-C(34) -> 32        (both correct)
      *>     NUMVAL(34), NUMVAL-C(34) -> 0141183460469231731687303715884
      *>     NUMVAL-F(34)             -> 7014118346046923173168730371588
      *> Those are Int128.MaxValue SATURATION ARTIFACTS - a plausible-looking 31-digit number, not a broken one -
      *> and EXECUTION CONTINUED PAST ALL THREE, so a FATAL exception condition was never set.
      *>
      *> This program runs with checking DISABLED, so 15.3's closing paragraph applies and an incorrect argument
      *> yields the implementor default 0. That is the observable that discriminates: 0 is the DEFAULT, whereas
      *> 0141183460469231731687303715884 was a value manufactured by saturation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB33NVCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> 31 digits - legal under every mode.
       01 S31 PIC X(44) VALUE "1234567890123456789012345.678901".
      *> 34 digits - legal under standard-decimal, too many under native.
       01 S34 PIC X(44) VALUE "1234567890123456789012345.678901234".
       01 C34 PIC X(44) VALUE "$1234567890123456789012345.678901234".
       01 F34 PIC X(44) VALUE "1234567890123456789012345678901234E+2".
       01 R   PIC S9(25)V9(6).
       01 V   PIC S9(9).
       PROCEDURE DIVISION.
      *> The 31-digit control: every producer returns the value.
           COMPUTE R = FUNCTION NUMVAL(S31)
           DISPLAY "NUMVAL-31=" R
      *> Over the native cap -> the 15.3 default 0, NOT a saturated value.
           COMPUTE R = FUNCTION NUMVAL(S34)
           DISPLAY "NUMVAL-34=" R
           COMPUTE R = FUNCTION NUMVAL-C(C34)
           DISPLAY "NUMVAL-C-34=" R
      *> NUMVAL-F counts the SIGNIFICAND only, so the E+2 exponent does not push it over on its own.
           COMPUTE R = FUNCTION NUMVAL-F(F34)
           DISPLAY "NUMVAL-F-34=" R
      *> ⚠ THE VALIDATORS MUST STILL AGREE AT THE SAME BOUNDARY - they were always right, and a fix that moved
      *> them would trade one asymmetry for another.
           COMPUTE V = FUNCTION TEST-NUMVAL(S31)
           DISPLAY "TEST-31=" V
           COMPUTE V = FUNCTION TEST-NUMVAL(S34)
           DISPLAY "TEST-34=" V
           COMPUTE V = FUNCTION TEST-NUMVAL-C(C34)
           DISPLAY "TEST-C-34=" V
           GOBACK.
END PROGRAM PB33NVCAP.
*>--- test
*> id: l1_numval_family_standard_decimal_cap
*> rules: [AR-15.67.3-4, AR-15.68.3-7, AR-15.69.3-3]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:15.67.3 AR4 (NUMVAL), §2023:15.68.3 AR7 (NUMVAL-C) and §2023:15.69.3 AR3 (NUMVAL-F) — the STANDARD-DECIMAL
      *> half of the digit cap, measured as a MATCHED PAIR one digit apart on each of the three functions.
      *> Each rule is two sentences; this fixture is about the second of them:
      *>   §2023:15.67.3 AR4 / §2023:15.68.3 AR7 "... If standard-decimal arithmetic is in effect, the total number of
      *>       digits in argument-1 shall not exceed 34."
      *>   §2023:15.69.3 AR3       "... If standard-decimal arithmetic is in effect, the total number of digits in
      *>       the significand of argument-1 shall not exceed 34."
      *> (cite.py --check 15.67.3 / 15.68.3 / 15.69.3 on those sentences -> OK at rules 4, 7 and 3.)
      *> The FIRST sentence of each rule bounds STANDARD-BINARY arithmetic at 35; that mode is declined on
      *> §2023:4.2.6 processor-dependence (kb/Work PB198, owner decision D-A; docs/CONFORMANCE.md §1/§2), so no
      *> compilation can put it in effect and the 35 is unreachable BY CONSTRUCTION rather than unwritten —
      *> ArithmeticModes.NumvalDigitCap records it anyway so the table has no hole.
      *>
      *> STANDARD-DECIMAL arithmetic is in effect by the OPTIONS paragraph (§2023:11.9.5). Checking is DISABLED
      *> (no >>TURN), so §2023:15.3's closing sentence supplies the observable for the reject half: "If the
      *> EC-ARGUMENT-FUNCTION exception condition is set to exist and checking for EC-ARGUMENT-FUNCTION is
      *> not enabled, the implementor defines the result of the function reference" — 0, documented in
      *> docs/CONFORMANCE.md. That is the same convention pb33_numval_family_digit_cap and
      *> l1_numval_family_cap_discriminators run under, and 0 is a value no legal argument here produces.
      *>
      *> ⛔ WHY THIS EXISTS BESIDE THE TWO NATIVE-CAP FIXTURES. pb33 and l1_numval_family_cap_discriminators
      *> pin the FIRST sentence of the sibling rules (§2023:15.67.3 AR3 / §2023:15.68.3 AR6 / §2023:15.69.3 AR2 — 31 under
      *> native), and conformance:cases/15.4.1-Numeric-and-integer-functions/pb60_numval_standard_decimal pins the 34/35 boundary for NUMVAL
      *> alone. Nothing measured the standard-decimal boundary on NUMVAL-C or on NUMVAL-F, and a cap is a
      *> BOUNDARY: only a matched pair astride it, on the function whose own rule is being measured, can
      *> tell 34 from 31 or from 35. The NUMVAL pair is carried here too so the three rules are measured in
      *> one mode, in one run, one digit apart.
      *>
      *> Hand-derived. The standard intermediate data item for standard-decimal arithmetic holds 34 digits
      *> (§2023:8.8.1.5.2), so a 34-digit argument is exact and its value comes back unrounded through the
      *> receiver-less DISPLAY channel:
      *>   NV34   "1234567890123456789012345.678901234"   25 + 9 = 34 digits  -> the value
      *>   NV35   "1234567890123456789012345.6789012345"  25 + 10 = 35        -> §2023:15.3 default 0
      *>   NVC34  "$1234567890123456789012345.678901234"  the currency string is not a digit (§2023:15.68.4 RV2),
      *>                                                  so this is 34      -> the value
      *>   NVC35  one more fraction digit = 35            -> 0
      *>   NVF34  "1234567890123456789012345.678901234"   34 significand digits, no exponent -> the value
      *>   NVFS34 "123456789012345678901234567.8901234E+1" 27 + 7 = 34 SIGNIFICAND digits inside a string
      *>          carrying 35 digits once the exponent's own digit is counted. Rule 3 bounds the
      *>          significand, so this argument is REQUIRED to be accepted; a whole-string cap would answer
      *>          0 here. Value = 123456789012345678901234567.8901234 x 10 = 1234567890123456789012345678.901234
      *>   NVF35  "12345678901234567890123456.789012345E+1" 26 + 9 = 35 significand digits -> 0
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NVSDCAP.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "NV34=" FUNCTION NUMVAL(
               "1234567890123456789012345.678901234").
           DISPLAY "NV35=" FUNCTION NUMVAL(
               "1234567890123456789012345.6789012345").
           DISPLAY "NVC34=" FUNCTION NUMVAL-C(
               "$1234567890123456789012345.678901234").
           DISPLAY "NVC35=" FUNCTION NUMVAL-C(
               "$1234567890123456789012345.6789012345").
           DISPLAY "NVF34=" FUNCTION NUMVAL-F(
               "1234567890123456789012345.678901234").
           DISPLAY "NVFS34=" FUNCTION NUMVAL-F(
               "123456789012345678901234567.8901234E+1").
           DISPLAY "NVF35=" FUNCTION NUMVAL-F(
               "12345678901234567890123456.789012345E+1").
           GOBACK.
       END PROGRAM L1NVSDCAP.
