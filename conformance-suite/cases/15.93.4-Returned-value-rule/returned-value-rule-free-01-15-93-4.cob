*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4511_test_numval_incomplete_cr_db
*> rules: [RV-15.93.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4511 - ISO 15.93.4 r1 b): "Otherwise, if one or more characters are in error, the position of
      *> the first character in error"; r1 c) (LENGTH + 1) is the "Otherwise" of no character in error, and the
      *> NOTE names "argument-1 contains valid characters but is incomplete". The trailing sign of a NUMVAL
      *> argument is + - CR or DB (15.67.3 r1), so a C or D that opens the pair is a VALID prefix: the first
      *> character in error is the one that fails to complete it, and text that ENDS after the C or D is
      *> incomplete (LENGTH + 1). The defect returned the position of the C or D itself.
      *> Hand-derived positions (1-based):
      *>   "4.5 D"      4 . 5 sp D            -> 6  ends after the D: r1 c, LENGTH + 1
      *>   "4.5 D   "   4 . 5 sp D sp sp sp   -> 6  the space after the D cannot complete DB
      *>   "1 D B"      1 sp D sp B           -> 4  the space after the D
      *>   "12CX"       1 2 C X               -> 4  the X
      *>   "12CR"       conforming            -> 0
      *>   "-12C"       1 2 with a leading sign admits no CR/DB, so the C itself is in error -> 4
      *> TEST-NUMVAL-C rides the same scan, so its twin rows must agree. Each is tested through a literal
      *> argument AND a data item (a literal may be folded at compile time, a data item reaches the runtime scan).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4511CRDB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X(5)  VALUE "4.5 D".
       01 A2 PIC X(8)  VALUE "4.5 D   ".
       01 A3 PIC X(5)  VALUE "1 D B".
       01 A4 PIC X(4)  VALUE "12CX".
       01 A5 PIC X(4)  VALUE "12CR".
       01 A6 PIC X(4)  VALUE "-12C".
       01 R PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL("4.5 D")
           DISPLAY "L1=" R
           COMPUTE R = FUNCTION TEST-NUMVAL(A1)
           DISPLAY "D1=" R
           COMPUTE R = FUNCTION TEST-NUMVAL("4.5 D   ")
           DISPLAY "L2=" R
           COMPUTE R = FUNCTION TEST-NUMVAL(A2)
           DISPLAY "D2=" R
           COMPUTE R = FUNCTION TEST-NUMVAL("1 D B")
           DISPLAY "L3=" R
           COMPUTE R = FUNCTION TEST-NUMVAL(A3)
           DISPLAY "D3=" R
           COMPUTE R = FUNCTION TEST-NUMVAL("12CX")
           DISPLAY "L4=" R
           COMPUTE R = FUNCTION TEST-NUMVAL(A4)
           DISPLAY "D4=" R
           COMPUTE R = FUNCTION TEST-NUMVAL("12CR")
           DISPLAY "L5=" R
           COMPUTE R = FUNCTION TEST-NUMVAL(A5)
           DISPLAY "D5=" R
           COMPUTE R = FUNCTION TEST-NUMVAL("-12C")
           DISPLAY "L6=" R
           COMPUTE R = FUNCTION TEST-NUMVAL(A6)
           DISPLAY "D6=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-C("4.5 D")
           DISPLAY "CL1=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-C(A2)
           DISPLAY "CD2=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-C(A3)
           DISPLAY "CD3=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-C(A4)
           DISPLAY "CD4=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-C(A5)
           DISPLAY "CD5=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-C(A6)
           DISPLAY "CD6=" R
           GOBACK.
       END PROGRAM PB4511CRDB.
*>--- test
*> id: standard-binary-test-numval-2002
*> rules: [RV-15.93.4-1]
*> portable: unverified
*>---
      *> The OTHER leg of the same clause, asserted separately: at --std 2002 the mode does
      *> not EXIST yet (STANDARD-BINARY was introduced by COBOL-2014), so the introduction
      *> gate COBOL0900 is what must fire -- not the 4.2.6 non-support screen. Two
      *> different obligations; collapsing them would let a regression in either hide
      *> behind the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SBTNV2002.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9(4)V9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL("12").
           DISPLAY R.
           STOP RUN.
*>--- test
*> id: standard-binary-test-numval-2014
*> rules: [RV-15.93.4-1]
*> portable: unverified
*>---
      *> D-A (owner protocol 2026-08-30): ARITHMETIC IS STANDARD-BINARY is DECLINED.
      *> Annex A.3 item 2 makes the clause processor-dependent, and ISO 4.2.6 gives the
      *> implementor the discretion not to claim support plus the duty to warn at compile
      *> time and to document the absence. WiseOwl COBOL's warning mechanism is the hard
      *> COBOL0806 (docs/CONFORMANCE.md 1 explains why an error rather than a warning).
      *> This case NAMES the function whose returned value 15.x defines in terms of the
      *> arithmetic mode, so the decline is proven on the path the inventory row is about
      *> and not merely on the clause in isolation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SBTNV2014.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9(4)V9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL("12").
           DISPLAY R.
           STOP RUN.
*>--- test
*> id: pb256_test_numval_leg_c_and_national
*> rules: [RV-15.93.4-1, RV-15.95.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB256 — §2023:15.93.4 RV1c / §2023:15.95.4 RV1c, the THIRD leg of the returned value, with its NOTE's
      *> three error kinds; and the NATIONAL alternative of §2023:15.93.3 AR1 / §2023:15.95.3 AR1, which no fixture had
      *> exercised in EITHER direction. Leg c) had been argued on a record whose rule text stops at leg b) and
      *> recorded on a record whose cited test is a digit-cap unit test, so its own text had no covering
      *> evidence anywhere; the national alternative was held as "correct by construction", which is reasoning.
      *>
      *> THE RULE (cite.py --check OK on each): §2023:15.93.4 RV1 "(FUNCTION LENGTH (argument-1) + 1)" with
      *>   "NOTE These errors include, but are not limited to: - argument-1 is zero-length, - argument-1
      *>   contains only spaces, - argument-1 contains valid characters but is incomplete, such as the string
      *>   ' +.'." §2023:15.95.4 RV1c carries the identical leg and the identical NOTE for TEST-NUMVAL-F.
      *> §2023:15.93.3 AR1 / §2023:15.95.3 AR1: "Argument-1 shall be an alphanumeric or national literal or a data item of
      *> class alphanumeric or national."
      *>
      *> ⛔ LEG c) IS THE LEG WHOSE VALUE IS AN ARITHMETIC EXPRESSION OVER ANOTHER FUNCTION, so the fixture
      *> measures that arithmetic rather than a constant: LEN pins FUNCTION LENGTH(NSP) = 4 beside NSP's own
      *> verdict of 5, on the SAME national item, so "LENGTH + 1" is observed and not assumed.
      *>
      *> Hand-derived, NATIVE arithmetic at --std 2023 (leg c) and the class rule are mode-independent):
      *>   Z    TEST-NUMVAL("")          -> 1   NOTE kind 1, zero-length: LENGTH 0 + 1
      *>   SP   TEST-NUMVAL(SP4)         -> 5   NOTE kind 2, only spaces: LENGTH 4 + 1
      *>   INC  TEST-NUMVAL(" +.")       -> 4   NOTE kind 3's VERBATIM example: LENGTH 3 + 1
      *>   SGN  TEST-NUMVAL("+")         -> 2   valid but incomplete, a sign alone: LENGTH 1 + 1
      *>   DOT  TEST-NUMVAL(".")         -> 2   valid but incomplete, a separator alone
      *>   SGS  TEST-NUMVAL("+ ")        -> 3   sign + trailing space-string, still no digit: LENGTH 2 + 1
      *>   FZ   TEST-NUMVAL-F("")        -> 1   the same leg on the E-form
      *>   FSP  TEST-NUMVAL-F(SP4)       -> 5
      *>   FIN  TEST-NUMVAL-F(" +.")     -> 4
      *>   FE   TEST-NUMVAL-F("1E")      -> 3   a dangling E is incomplete, NOT a character in error
      *>   FES  TEST-NUMVAL-F("1E+")     -> 4   nor is an exponent sign with no digit
      *> NATIONAL — positions are NATIONAL CHARACTER POSITIONS, one per position, which is why NB's verdict
      *> discriminates: a byte-counted image of N"12 34" would answer 7, not 4.
      *>   NA   TEST-NUMVAL(NA)   N"123.45  " -> 0  conforms; the trailing national spaces are r2's
      *>   NB   TEST-NUMVAL(NB)   N"12 34"    -> 4  §2023:15.93.4 RV1b 1 — first non-space after the space
      *>   NC   TEST-NUMVAL(NC)   N"123cr"    -> 0  §2023:15.67.3 AR1's national CR bullet, "uppercase or
      *>                                            lowercase, or a combination"
      *>   NL   TEST-NUMVAL(N"12.5")          -> 0  the national LITERAL form of the argument rule
      *>   LEN  FUNCTION LENGTH(NSP)          -> 4  leg c)'s own operand, on national character positions
      *>   NS   TEST-NUMVAL(NSP)  N"    "     -> 5  leg c) over a NATIONAL item: LENGTH 4 + 1
      *>   NF   TEST-NUMVAL-F(N"1.5E+3")      -> 0  the E-form over a national literal (§2023:15.69.3 AR1's
      *>                                            national-E bullet)
      *>   NFB  TEST-NUMVAL-F(NFB) N"1 2E+3"  -> 3  §2023:15.95.4 RV1b 1 over national positions
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB256LGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R   PIC S9(9).
       01 SP4 PIC X(4) VALUE SPACES.
       01 NA  PIC N(8) VALUE N"123.45  ".
       01 NB  PIC N(5) VALUE N"12 34".
       01 NC  PIC N(5) VALUE N"123cr".
       01 NSP PIC N(4) VALUE N"    ".
       01 NFB PIC N(6) VALUE N"1 2E+3".
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL("")
           IF R = 1 DISPLAY "Z OK" ELSE DISPLAY "Z BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(SP4)
           IF R = 5 DISPLAY "SP OK" ELSE DISPLAY "SP BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(" +.")
           IF R = 4 DISPLAY "INC OK" ELSE DISPLAY "INC BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL("+")
           IF R = 2 DISPLAY "SGN OK" ELSE DISPLAY "SGN BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(".")
           IF R = 2 DISPLAY "DOT OK" ELSE DISPLAY "DOT BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL("+ ")
           IF R = 3 DISPLAY "SGS OK" ELSE DISPLAY "SGS BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("")
           IF R = 1 DISPLAY "FZ OK" ELSE DISPLAY "FZ BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(SP4)
           IF R = 5 DISPLAY "FSP OK" ELSE DISPLAY "FSP BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(" +.")
           IF R = 4 DISPLAY "FIN OK" ELSE DISPLAY "FIN BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E")
           IF R = 3 DISPLAY "FE OK" ELSE DISPLAY "FE BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+")
           IF R = 4 DISPLAY "FES OK" ELSE DISPLAY "FES BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(NA)
           IF R = 0 DISPLAY "NA OK" ELSE DISPLAY "NA BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(NB)
           IF R = 4 DISPLAY "NB OK" ELSE DISPLAY "NB BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(NC)
           IF R = 0 DISPLAY "NC OK" ELSE DISPLAY "NC BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(N"12.5")
           IF R = 0 DISPLAY "NL OK" ELSE DISPLAY "NL BAD " R END-IF
           COMPUTE R = FUNCTION LENGTH(NSP)
           IF R = 4 DISPLAY "LEN OK" ELSE DISPLAY "LEN BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(NSP)
           IF R = 5 DISPLAY "NS OK" ELSE DISPLAY "NS BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(N"1.5E+3")
           IF R = 0 DISPLAY "NF OK" ELSE DISPLAY "NF BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(NFB)
           IF R = 3 DISPLAY "NFB OK" ELSE DISPLAY "NFB BAD " R END-IF
           GOBACK.
       END PROGRAM PB256LGC.
*>--- test
*> id: pb256_test_numval_mode_flags
*> rules: [RV-15.93.4-1, RV-15.95.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB256 — ⛔ THE TWO COMPILER-SIDE FLAGS THE TEST- SCANNERS TAKE AS PARAMETERS, MEASURED FROM
      *> THE SOURCE CONSTRUCT THAT SETS THEM. NvScan/NvfScan receive `commaMode` and `digitCap` as arguments;
      *> the arms that COMPUTE them live in the compiler (IntrinsicRenderer.CommaFlag reads
      *> ctx.Data.DecimalPointIsComma; IntrinsicRenderer.DigitCapFlag reads ArithmeticModes.NumvalDigitCap of
      *> the OPTIONS paragraph's mode). Every existing test supplied both as LITERALS, so those arms had no
      *> coverage of any kind for TEST-NUMVAL. Three compilation units, one per state of the two flags —
      *> and each flag is measured in BOTH directions, because a dead arm and a live one differ only on the
      *> case the other state would answer differently.
      *>
      *> §2023:15.67.3 AR5 (imported into TEST-NUMVAL by §2023:15.93.4 RV1a): "The character period in argument-1
      *> represents the decimal separator. When the DECIMAL-POINT IS COMMA clause is specified, the
      *> character comma shall be used in argument-1 instead of the character period to represent the
      *> decimal separator" — cite.py --check 15.67.3 -> OK, rule 5. §2023:15.69.3 AR4 says it for NUMVAL-F
      *> (§2023:15.95.4 RV1a) — same sentence, rule 4.
      *> §2023:15.93.4 RV1b 2 / 4 and §2023:15.95.4 RV1b 2 / 4 condition the digit cap on the arithmetic mode:
      *> 31 native, 34 standard-decimal. ARITHMETIC IS STANDARD — the COBOL-2002 mode, obsolete 2014 and
      *> removed 2023 — takes 31 in both editions that have it (kb/Work PB5718): 2002 writes one cap,
      *> "digit is a string of one to 31 digits" (§2002:15.54.2 AR1), and 2014 names it beside native,
      *> "If either standard arithmetic or native arithmetic is in effect, because the character in
      *> error for an argument that is greater than 31 digits is the 32nd digit" (§2014:15.86.3 RV1).
      *>
      *> Hand-derived. Unit PB256NAT (no SPECIAL-NAMES, no OPTIONS — period separator, native 31 cap):
      *>   P1 TEST-NUMVAL("1.5")        -> 0   the period IS the separator
      *>   P2 TEST-NUMVAL("1,5")        -> 2   a comma is not a NUMVAL character; the ',' is first in error
      *>   P3 TEST-NUMVAL-F("1.5E+1")   -> 0
      *>   P4 TEST-NUMVAL-F("1,5E+1")   -> 2
      *>   P5 TEST-NUMVAL(32 '1's)      -> 32  §2023:15.93.4 RV1b 2 — the native 31 cap's 32nd digit
      *>   P6 TEST-NUMVAL-C("$1,234.56") -> 0  §2023:15.68.3 AR4 d — period decimals, comma groups
      *>   P7 TEST-NUMVAL-C("$1.234,56") -> 7  the SWAPPED spelling: the '.' takes the decimal role, so the
      *>                                       ',' at position 7 is a grouping separator AFTER it, which
      *>                                       r4 a)'s format does not admit
      *>   P8 NUMVAL-C("$1,234.56")     -> 1234.56  the value twin of P6
      *> Unit PB256DPC (DECIMAL-POINT IS COMMA) — every verdict is the MIRROR of PB256NAT's. ⛔ NUMVAL-C is
      *> here because §2023:15.68.3 AR4 d swaps BOTH roles, not just one, so its mirror pair is the only shape that
      *> can tell a live compiler arm from a dead one:
      *>   D1 TEST-NUMVAL("1,5")        -> 0   the comma IS the separator now
      *>   D2 TEST-NUMVAL("1.5")        -> 2   and the period is no longer a NUMVAL character at all
      *>   D3 TEST-NUMVAL-F("1,5E+1")   -> 0
      *>   D4 TEST-NUMVAL-F("1.5E+1")   -> 2
      *>   D5 TEST-NUMVAL-C("$1.234,56") -> 0  r4 d — "the character comma shall be used in argument-1 to
      *>                                       represent the decimal separator and the character period
      *>                                       shall be used to represent the grouping separator"
      *>   D6 TEST-NUMVAL-C("$1,234.56") -> 7  the exact string P6 accepts, now in error at the '.'
      *>   D7 NUMVAL-C("$1.234,56")     -> 1234,56  the value twin (the COBOL literal takes the comma too)
      *> Unit PB256STD (OPTIONS. ARITHMETIC IS STANDARD.) — the cap is native's 31 (kb/Work PB5718):
      *>   S1 TEST-NUMVAL(32 digits)    -> 32  the 31 cap's 32nd digit, as PB256NAT's P5
      *>   S2 TEST-NUMVAL(35 digits)    -> 32  the same 32nd digit, never the 34 cap's 35th
      *>   S3 TEST-NUMVAL-F(32-digit significand E+1) -> 32  §2002:15.56.2 AR2, "shall not exceed 31"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB256NAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       01 V PIC S9(9)V99.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL("1.5")
           IF R = 0 DISPLAY "P1 OK" ELSE DISPLAY "P1 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL("1,5")
           IF R = 2 DISPLAY "P2 OK" ELSE DISPLAY "P2 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1.5E+1")
           IF R = 0 DISPLAY "P3 OK" ELSE DISPLAY "P3 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1,5E+1")
           IF R = 2 DISPLAY "P4 OK" ELSE DISPLAY "P4 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(
               "12345678901234567890123456789012")
           IF R = 32 DISPLAY "P5 OK" ELSE DISPLAY "P5 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-C("$1,234.56")
           IF R = 0 DISPLAY "P6 OK" ELSE DISPLAY "P6 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-C("$1.234,56")
           IF R = 7 DISPLAY "P7 OK" ELSE DISPLAY "P7 BAD " R END-IF
           COMPUTE V = FUNCTION NUMVAL-C("$1,234.56")
           IF V = 1234.56 DISPLAY "P8 OK" ELSE DISPLAY "P8 BAD " V END-IF
           CALL "PB256DPC"
           CALL "PB256STD"
           GOBACK.
       END PROGRAM PB256NAT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB256DPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       01 V PIC S9(9)V99.
       PROCEDURE DIVISION.
       DPC.
           COMPUTE R = FUNCTION TEST-NUMVAL("1,5")
           IF R = 0 DISPLAY "D1 OK" ELSE DISPLAY "D1 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL("1.5")
           IF R = 2 DISPLAY "D2 OK" ELSE DISPLAY "D2 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1,5E+1")
           IF R = 0 DISPLAY "D3 OK" ELSE DISPLAY "D3 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1.5E+1")
           IF R = 2 DISPLAY "D4 OK" ELSE DISPLAY "D4 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-C("$1.234,56")
           IF R = 0 DISPLAY "D5 OK" ELSE DISPLAY "D5 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-C("$1,234.56")
           IF R = 7 DISPLAY "D6 OK" ELSE DISPLAY "D6 BAD " R END-IF
           COMPUTE V = FUNCTION NUMVAL-C("$1.234,56")
           IF V = 1234,56 DISPLAY "D7 OK" ELSE DISPLAY "D7 BAD " V END-IF
           GOBACK.
       END PROGRAM PB256DPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB256STD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       PROCEDURE DIVISION.
       STD.
           COMPUTE R = FUNCTION TEST-NUMVAL(
               "12345678901234567890123456789012")
           IF R = 32 DISPLAY "S1 OK" ELSE DISPLAY "S1 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(
               "12345678901234567890123456789012345")
           IF R = 32 DISPLAY "S2 OK" ELSE DISPLAY "S2 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(
               "12345678901234567890123456789012E+1")
           IF R = 32 DISPLAY "S3 OK" ELSE DISPLAY "S3 BAD " R END-IF
           GOBACK.
       END PROGRAM PB256STD.
*>--- test
*> id: pb256_test_numval_standard_decimal
*> rules: [RV-15.93.4-1, RV-15.95.4-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB256 — ⛔ THE COMPILER-SIDE ARM, MEASURED END TO END. The §2023:15.93.4 / §2023:15.95.4 digit-cap
      *> sub-notes are ARITHMETIC-MODE conditioned, and the mode is read at COMPILE time: the OPTIONS
      *> paragraph -> ArithmeticModes.NumvalDigitCap -> IntrinsicRenderer.DigitCapFlag -> the emitted
      *> `digitCap:` named argument -> NvScan/NvfScan. Before this fixture the ONLY coverage of those
      *> sub-notes for the TEST- twins passed the cap as a LITERAL from a unit test, so every arm left of
      *> the runtime scan was unmeasured and a mode that resolved to the wrong cap would have gone unseen.
      *>
      *> THE CAP RULES (both re-derived; cite.py --check OK on each sentence):
      *>   §2023:15.67.3 AR4  "If standard-decimal arithmetic is in effect, the total number of digits in
      *>                argument-1 shall not exceed 34."          (NUMVAL, imported by §2023:15.93.4 RV1a)
      *>   §2023:15.69.3 AR3  "If standard-decimal arithmetic is in effect, the total number of digits in the
      *>                significand of argument-1 shall not exceed 34."                      (NUMVAL-F)
      *>   §2023:15.93.4 RV1b 4  "If standard-decimal arithmetic is in effect, and the argument has more than
      *>                34 digits, the returned value is the position of the 35th digit if no prior error
      *>                has been found."
      *>   §2023:15.95.4 RV1b 4  "... the returned value is the position of the 35th digit of the significand
      *>                because the character in error for a significand longer than 34 digits is the 35th
      *>                digit."
      *>   §2023:15.95.4 RV1b 5  "If standard-decimal arithmetic, or standard-binary arithmetic is in effect,
      *>                and the exponent in the argument contains more than four significant digits, the
      *>                returned value is the position of the fifth digit of the exponent."
      *> The standard-binary halves of r4/r3 (35) are UNREACHABLE: the mode is declined on §2023:4.2.6
      *> processor-dependence (kb/Work PB198; docs/CONFORMANCE.md §1/§2), pinned by
      *> conformance:cases/15.93.4-Returned-value-rule/standard-binary-test-numval-2014. ArithmeticModes.NumvalDigitCap records the
      *> 35 anyway so the table has no hole.
      *>
      *> Hand-derived, with STANDARD-DECIMAL arithmetic in effect by the OPTIONS paragraph (§2023:11.9.5):
      *>   NV32  32 '1's                    -> 0   ⛔ THE DISCRIMINATOR: 32 digits are legal under the
      *>                                          34 cap. Under NATIVE (§2023:15.67.3 AR3's 31) this same
      *>                                          argument answers 32, so a golden that saw only the
      *>                                          35-digit case could not tell a live arm from a dead one.
      *>   NV34  34 '1's                    -> 0   the boundary itself
      *>   NV35  35 '1's                    -> 35  r1 b) 4 — the 35th digit's own position
      *>   NVDOT "1234567890123456789012345.6789012345"  (25 + 10 = 35 digits)
      *>                                    -> 36  the position of the 35th DIGIT, which the decimal
      *>                                          separator at character 26 pushes to character 36 — the
      *>                                          rule names a digit ordinal, not a character count
      *>   NF32  32-digit significand E+1   -> 0   §2023:15.69.3 AR3 bounds the SIGNIFICAND; native gives 32
      *>   NF34  34-digit significand E+1   -> 0   the boundary
      *>   NF35  35-digit significand E+1   -> 35  §2023:15.95.4 RV1b 4
      *>   NFEXP "1E+12345"                 -> 8   §2023:15.95.4 RV1b 5 under the mode the rule names — the
      *>                                          fifth exponent digit's own position
      *>   NC32  "$" + 32 '1's              -> 0   §2023:15.68.3 AR7's standard-decimal 34 (via §2023:15.94.3 AR1). The
      *>                                          currency string is not a digit (§2023:15.68.4 RV2), so the 32
      *>                                          digits start at character 2 and native would answer 33
      *>   NC35  "$" + 35 '1's              -> 36  §2023:15.94.4 RV1b 4 — the 35th DIGIT sits at character 36
      *>                                          because the currency occupies character 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB256SD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL(
               "12345678901234567890123456789012")
           IF R = 0 DISPLAY "NV32 OK" ELSE DISPLAY "NV32 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(
               "1234567890123456789012345678901234")
           IF R = 0 DISPLAY "NV34 OK" ELSE DISPLAY "NV34 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(
               "12345678901234567890123456789012345")
           IF R = 35 DISPLAY "NV35 OK" ELSE DISPLAY "NV35 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(
               "1234567890123456789012345.6789012345")
           IF R = 36 DISPLAY "NVDOT OK" ELSE DISPLAY "NVDOT BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(
               "12345678901234567890123456789012E+1")
           IF R = 0 DISPLAY "NF32 OK" ELSE DISPLAY "NF32 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(
               "1234567890123456789012345678901234E+1")
           IF R = 0 DISPLAY "NF34 OK" ELSE DISPLAY "NF34 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(
               "12345678901234567890123456789012345E+1")
           IF R = 35 DISPLAY "NF35 OK" ELSE DISPLAY "NF35 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+12345")
           IF R = 8 DISPLAY "NFEXP OK" ELSE DISPLAY "NFEXP BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-C(
               "$12345678901234567890123456789012")
           IF R = 0 DISPLAY "NC32 OK" ELSE DISPLAY "NC32 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-C(
               "$12345678901234567890123456789012345")
           IF R = 36 DISPLAY "NC35 OK" ELSE DISPLAY "NC35 BAD " R END-IF
           GOBACK.
       END PROGRAM PB256SD.
*>--- test
*> id: test_validators_below_2002
*> rules: [RV-15.93.4-1, RV-15.95.4-1, FMT-15.90.2]
*> portable: unverified
*>---
      *> ISO §2023:15.90 TEST-DATE-YYYYMMDD / §2023:15.91 TEST-DAY-YYYYDDD / §2023:15.93 TEST-NUMVAL / §2023:15.94
      *> TEST-NUMVAL-C / §2023:15.95 TEST-NUMVAL-F are COBOL-2002 introductions (§2023:15.90/§2023:15.91 carry direct
      *> in-spec 2002 attribution, D.31.3.1; PHASE-11-scout-notes.md spec:validators). Below 2002 the D8
      *> catalog window rejects each reference BY NAME — COBOL1502 (IntrinsicBinder window gate).
      *> ⚠ TEST-NUMVAL-F was the one member of the quartet this fixture did not name, so its gate was
      *> unmeasured while its three siblings' was pinned (kb/Work PB256 — the edition-gate half of the
      *> §2023:15.95 rows' evidence).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P11TESTV85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R2 PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(20240229)
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(2024366)
           COMPUTE R2 = FUNCTION TEST-NUMVAL("123.45")
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("$1,234.56")
           COMPUTE R2 = FUNCTION TEST-NUMVAL-F("1.5E+3")
           STOP RUN.
