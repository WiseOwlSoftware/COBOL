*>--- conformance-case
*> id: pb33_numval_family_digit_cap
*> rules: [AR-15.67.3-3, AR-15.68.3-6, RV-15.93.4-1,
*>    2014-AR-15.62.2-3, 2014-RV-15.86.3-1, RV-15.94.4-1,
*>    2002-RV-15.75.3-1, 2002-RV-15.76.3-1, 2014-RV-15.87.3-1]
*> accept: {from: 2002}
*> source-format: free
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
      *> 34 digits too, but a space inside them comes first: "the position of the 32nd digit if no prior error is
      *> found" (15.93.4 RV1 b 2, 15.94.4 RV1 b 2), so the character behind that space is the one in error.
       01 P34 PIC X(44) VALUE "1 234567890123456789012345678901234".
       01 Q34 PIC X(44) VALUE "$1 234567890123456789012345678901234".
       01 R   PIC S9(25)V9(6).
       01 V   PIC S9(9).
01  R-E PIC +9999999999999999999999999.999999.
01  V-E PIC +999999999.
       PROCEDURE DIVISION.
      *> The 31-digit control: every producer returns the value.
           COMPUTE R = FUNCTION NUMVAL(S31)
           MOVE R TO R-E
           DISPLAY "NUMVAL-31=" R-E
      *> Over the native cap -> the 15.3 default 0, NOT a saturated value.
      *> NUMVAL-F counts the SIGNIFICAND only, so the E+2 exponent does not push it over on its own.
      *> ⚠ THE VALIDATORS MUST STILL AGREE AT THE SAME BOUNDARY - they were always right, and a fix that moved
      *> them would trade one asymmetry for another.
           COMPUTE V = FUNCTION TEST-NUMVAL(S31)
           MOVE V TO V-E
           DISPLAY "TEST-31=" V-E
           COMPUTE V = FUNCTION TEST-NUMVAL(S34)
           MOVE V TO V-E
           DISPLAY "TEST-34=" V-E
           COMPUTE V = FUNCTION TEST-NUMVAL-C(C34)
           MOVE V TO V-E
           DISPLAY "TEST-C-34=" V-E
           COMPUTE V = FUNCTION TEST-NUMVAL(P34)
           MOVE V TO V-E
           DISPLAY "TEST-PRIOR=" V-E
           COMPUTE V = FUNCTION TEST-NUMVAL-C(Q34)
           MOVE V TO V-E
           DISPLAY "TEST-C-PRIOR=" V-E
           STOP RUN.
