*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1-lowest-algebraic-argument-1-shape
*> rules: [AR-15.58.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.58.3 AR1 — "Argument-1 shall be a data item of category numeric or numeric-edited and
      *> shall not be an integer function or numeric function." FOUR violations, one for each clause of the
      *> rule; every one draws COBOL1516.
      *>   (a) AN PIC X(5) — category alphanumeric (§2023:8.5.2.1 Table 2), neither category the rule admits.
      *>   (b) FUNCTION LENGTH — "The type of this function is integer" (§2023:15.50.1): an INTEGER FUNCTION.
      *>   (c) FUNCTION ABS over a NON-integer numeric argument — §2023:15.7.1's type table gives function type
      *>       Numeric for a Numeric argument (Integer only for an Integer one): a NUMERIC FUNCTION.
      *>   (d) FUNCTION L1-LOWFN — a user-defined function's returned value. The exclusion has to be WRITTEN
      *>       because §2023:8.5.2.12 items 6/7 put "a numeric function" and "an integer function" in category
      *>       numeric, so the category half alone would admit exactly what the second half forbids.
      *> ⚠ TWO-ARM NOTE: conformance:cases/15.43.3-Argument-rules/algebraic-udf-argument pins (d) for the HIGHEST-ALGEBRAIC twin
      *> (§2023:15.43.3 AR1) only. The LOWEST-ALGEBRAIC arm of the same rule had no fixture of its own.
      *> The ADMIT side is conformance:cases/15.58.3-Argument-rules/l1_lowest_algebraic_value_rule (one numeric and two
      *> numeric-edited arguments folding), so a compiler that refused every argument would fail there while
      *> passing here.
      *> reject-at omits 85: LOWEST-ALGEBRAIC is not one of the 1989 Intrinsic Function Module's functions,
      *> so below 2002 the reference is rejected by the introduction gate instead — a different rule.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. L1-LOWFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R-OUT PIC S9(4).
       PROCEDURE DIVISION RETURNING R-OUT.
           MOVE 7 TO R-OUT.
           GOBACK.
       END FUNCTION L1-LOWFN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1LOWARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION L1-LOWFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AN  PIC X(5) VALUE "ABCDE".
       01 NV  PIC S9(4)V99 VALUE -12.50.
       01 R   PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION LOWEST-ALGEBRAIC(AN).
           COMPUTE R = FUNCTION LOWEST-ALGEBRAIC(FUNCTION LENGTH(AN)).
           COMPUTE R = FUNCTION LOWEST-ALGEBRAIC(FUNCTION ABS(NV)).
           COMPUTE R = FUNCTION LOWEST-ALGEBRAIC(FUNCTION L1-LOWFN).
           DISPLAY R.
           STOP RUN.
       END PROGRAM L1LOWARG.
*>--- test
*> id: l1_lowest_algebraic_value_rule
*> rules: [AR-15.58.3-1, AR-15.58.3-2, RV-15.58.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.58.4 RV2 — the LOWEST-ALGEBRAIC returned value, over the shapes the clause's own NOTE
      *> enumerates, plus the §2023:15.58.3 AR2 ADMIT side (that bar is CONDITIONAL on standard-decimal).
      *>
      *> THE RULE: "The value returned is equal to the lowest finite algebraic value that may be represented
      *> in argument-1." (§2023:15.58.4 RV2). Its NOTE tabulates seven argument shapes; the first seven DISPLAYs
      *> below reproduce that table, each value re-derived from the description rather than copied:
      *>   S999                  signed, 3 digit positions, scale 0 -> the all-nines magnitude negated: -999
      *>   S9(4) USAGE BINARY    §2023:13.18.60.4 GR4 sizes USAGE BINARY to "the maximum range of values implied by
      *>                         the associated decimal picture character-string", so the PICTURE's 4 digits
      *>                         bound it (not the 2-byte container): -9999
      *>   99V9(3)               UNSIGNED — no negative value is representable, so the lowest IS zero, carried
      *>                         at the item's own scale: 0.000
      *>   $**,**9.99BCR         numeric-edited: 5 integer digit positions (4 '*' + '9') and 2 fraction ones;
      *>                         '$' is a FIXED insertion (one occurrence) and 'B' an insertion, neither a
      *>                         digit position; 'CR' makes the mask sign-representable: -99999.99
      *>   $**,**9.99            the same capacity with NO sign symbol anywhere in the mask, so no negative
      *>                         value may be represented: 0
      *>   BINARY-CHAR SIGNED    §2023:13.18.60.4 GR21 leaves the representation and length implementor-defined;
      *>                         WiseOwl COBOL documents 1 byte, two's complement (CONFORMANCE.md A.1 items
      *>                         206/207), which is exactly the NOTE's "assuming an 8-bit twos-complement
      *>                         representation": -128
      *>   BINARY-CHAR UNSIGNED  the same container unsigned — §2023:13.18.60.4 GR12's range for it starts at 0
      *>                         and no negative value is representable: 0
      *>
      *> THE EIGHTH LINE IS §2023:15.58.3 RULE 2's ADMIT SIDE. Rule 2 bars a standard binary floating-point
      *> argument-1 only "If standard-decimal arithmetic is in effect"; no ARITHMETIC clause is written here,
      *> so §2023:11.9.5.2 GR4 makes NATIVE arithmetic effective and the FLOAT-BINARY-64 item is LEGAL source.
      *> §2023:13.18.60.4 GR15 pins that usage to ISO/IEC 60559 binary64, whose lowest FINITE value is
      *> -(2 - 2**-52) x 2**1023 = -1.7976931348623157E+308. The bound is one-sided on purpose: any literal
      *> farther from zero than the carrier's own maximum (1.798E+308, say) is not a representable binary64
      *> literal, so a two-sided test cannot be written under this mode. The REJECT side of rule 2 is
      *> conformance:cases/15.58.3-Argument-rules/l1-lowest-algebraic-std-decimal-binary-float — the pair is what proves the bar
      *> is mode-conditional rather than a blanket refusal of floating-point arguments.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1LOWRV2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-S999    PIC S999.
       01 B-S9KBIN  PIC S9(4) USAGE BINARY.
       01 C-99V999  PIC 99V9(3).
       01 D-EDCR    PIC $**,**9.99BCR.
       01 E-EDPLAIN PIC $**,**9.99.
       01 F-BCS     USAGE BINARY-CHAR SIGNED.
       01 G-BCU     USAGE BINARY-CHAR UNSIGNED.
       01 H-FB64    USAGE FLOAT-BINARY-64.
       01 SR        PIC -9(6).9(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LOWEST-ALGEBRAIC(A-S999)    TO SR
           DISPLAY "S999=" SR
           MOVE FUNCTION LOWEST-ALGEBRAIC(B-S9KBIN)  TO SR
           DISPLAY "S9K-BINARY=" SR
           MOVE FUNCTION LOWEST-ALGEBRAIC(C-99V999)  TO SR
           DISPLAY "U99V999=" SR
           MOVE FUNCTION LOWEST-ALGEBRAIC(D-EDCR)    TO SR
           DISPLAY "EDITED-CR=" SR
           MOVE FUNCTION LOWEST-ALGEBRAIC(E-EDPLAIN) TO SR
           DISPLAY "EDITED-PLAIN=" SR
           MOVE FUNCTION LOWEST-ALGEBRAIC(F-BCS)     TO SR
           DISPLAY "BINCHAR-SIGNED=" SR
           MOVE FUNCTION LOWEST-ALGEBRAIC(G-BCU)     TO SR
           DISPLAY "BINCHAR-UNSIGNED=" SR
           IF FUNCTION LOWEST-ALGEBRAIC(H-FB64) < -1.79E+308
               DISPLAY "FB64-NATIVE=OK"
           ELSE
               DISPLAY "FB64-NATIVE=BAD"
           END-IF
           GOBACK.
       END PROGRAM L1LOWRV2.
*>--- test
*> id: l1-lowest-algebraic-std-decimal-binary-float
*> rules: [AR-15.58.3-2]
*> portable: unverified
*>---
      *> ISO §2023:15.58.3 AR2 — "If standard-decimal arithmetic is in effect, argument-1 shall not be a data
      *> item whose data description entry specifies a standard binary floating-point usage." §2023:3.166 defines
      *> the term outright: "usages float-binary-32, float-binary-64, and float-binary-128". The OPTIONS
      *> paragraph writes ARITHMETIC IS STANDARD-DECIMAL (§2023:11.9.5.1), which §2023:11.9.5.2 GR3 puts in effect for
      *> this source element, so the FLOAT-BINARY-64 argument-1 below is illegal source: COBOL1516.
      *>
      *> THE CONDITION IS LOAD-BEARING, so this fixture is only half the evidence. The IDENTICAL item under
      *> the default NATIVE arithmetic (§2023:11.9.5.2 GR4 — no ARITHMETIC clause, so NATIVE) is LEGAL and folds:
      *> conformance:cases/15.58.3-Argument-rules/l1_lowest_algebraic_value_rule, the line "FB64-NATIVE=OK". A compiler that simply
      *> refused every floating-point argument would pass THIS case and fail that one.
      *>
      *> ⚠ reject-at omits 85 and 2002: ARITHMETIC IS STANDARD-DECIMAL and USAGE FLOAT-BINARY-64 are both
      *> COBOL-2014 introductions (constructs.json arithmetic-standard-decimal-2014 /
      *> usage-float-binary64-2014), so below 2014 the program is rejected by the introduction gate instead —
      *> a different rule, and an .err match there would be a false green.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1LOWSD2.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FB64 USAGE FLOAT-BINARY-64.
       01 SR   PIC -9(6).9(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LOWEST-ALGEBRAIC(FB64) TO SR.
           DISPLAY SR.
           STOP RUN.
       END PROGRAM L1LOWSD2.
