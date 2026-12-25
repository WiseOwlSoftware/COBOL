*>--- conformance-case
*> id: pb256_test_numval_mode_flags
*> rules: [RV-15.93.4-1, RV-15.95.4-1, 2014-RV-15.86.3-1]
*> accept: [2002, 2014]
*> requires: [arithmetic-standard-2002]
*> source-format: free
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
       01  R-E PIC +999999999.
       01  V-E PIC +999999999.99.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL("1.5")
           IF R = 0 DISPLAY "P1 OK" ELSE
           MOVE R TO R-E
           DISPLAY "P1 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL("1,5")
           IF R = 2 DISPLAY "P2 OK" ELSE
           MOVE R TO R-E
           DISPLAY "P2 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1.5E+1")
           IF R = 0 DISPLAY "P3 OK" ELSE
           MOVE R TO R-E
           DISPLAY "P3 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1,5E+1")
           IF R = 2 DISPLAY "P4 OK" ELSE
           MOVE R TO R-E
           DISPLAY "P4 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(
               "12345678901234567890123456789012")
           IF R = 32 DISPLAY "P5 OK" ELSE
           MOVE R TO R-E
           DISPLAY "P5 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-C("$1,234.56")
           IF R = 0 DISPLAY "P6 OK" ELSE
           MOVE R TO R-E
           DISPLAY "P6 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-C("$1.234,56")
           IF R = 7 DISPLAY "P7 OK" ELSE
           MOVE R TO R-E
           DISPLAY "P7 BAD " R-E END-IF
           COMPUTE V = FUNCTION NUMVAL-C("$1,234.56")
           IF V = 1234.56 DISPLAY "P8 OK" ELSE
           MOVE V TO V-E
           DISPLAY "P8 BAD " V-E END-IF
           CALL "PB256DPC"
           CALL "PB256STD"
           STOP RUN.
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
       01  R-E PIC +999999999.
       01  V-E PIC +999999999,99.
       PROCEDURE DIVISION.
       DPC.
           COMPUTE R = FUNCTION TEST-NUMVAL("1,5")
           IF R = 0 DISPLAY "D1 OK" ELSE
           MOVE R TO R-E
           DISPLAY "D1 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL("1.5")
           IF R = 2 DISPLAY "D2 OK" ELSE
           MOVE R TO R-E
           DISPLAY "D2 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1,5E+1")
           IF R = 0 DISPLAY "D3 OK" ELSE
           MOVE R TO R-E
           DISPLAY "D3 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1.5E+1")
           IF R = 2 DISPLAY "D4 OK" ELSE
           MOVE R TO R-E
           DISPLAY "D4 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-C("$1.234,56")
           IF R = 0 DISPLAY "D5 OK" ELSE
           MOVE R TO R-E
           DISPLAY "D5 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-C("$1,234.56")
           IF R = 7 DISPLAY "D6 OK" ELSE
           MOVE R TO R-E
           DISPLAY "D6 BAD " R-E END-IF
           COMPUTE V = FUNCTION NUMVAL-C("$1.234,56")
           IF V = 1234,56 DISPLAY "D7 OK" ELSE
           MOVE V TO V-E
           DISPLAY "D7 BAD " V-E END-IF
           GOBACK.
       END PROGRAM PB256DPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB256STD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       01  R-E PIC +999999999.
       PROCEDURE DIVISION.
       STD.
           COMPUTE R = FUNCTION TEST-NUMVAL(
               "12345678901234567890123456789012")
           IF R = 32 DISPLAY "S1 OK" ELSE
           MOVE R TO R-E
           DISPLAY "S1 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL(
               "12345678901234567890123456789012345")
           IF R = 32 DISPLAY "S2 OK" ELSE
           MOVE R TO R-E
           DISPLAY "S2 BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(
               "12345678901234567890123456789012E+1")
           IF R = 32 DISPLAY "S3 OK" ELSE
           MOVE R TO R-E
           DISPLAY "S3 BAD " R-E END-IF
           GOBACK.
       END PROGRAM PB256STD.
