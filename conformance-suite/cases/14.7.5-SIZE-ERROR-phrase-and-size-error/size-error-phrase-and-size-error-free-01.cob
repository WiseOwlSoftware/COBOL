*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb91_native_overflow_outside_arithmetic
*> rules: [GR-14.7.5-2, GR-14.7.5-3, GR-14.7.5-5, GR-14.7.5-L3.2, DOC-A.1-179]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> PB91 - a NATIVE (Int128-carrier) intermediate that overflows, or a zero divisor, in a NON-arithmetic context
      *> under >>TURN EC-SIZE checking is the size error condition 14.7.5's no-phrase rule 3 names ("if an arithmetic
      *> operation on an intermediate data item ... would cause the new nonzero value to be farther from zero ... than
      *> is allowed for the intermediate data item"), disposed per 14.6.13.1.3 exactly like PB75's decimal carrier: a
      *> USE declarative runs and RESUME AT NEXT STATEMENT continues after the offending statement (#5); an enclosing
      *> exception-checking PERFORM's WHEN handler runs (#4); an arithmetic statement's own ON SIZE ERROR still takes
      *> precedence (#1). Before PB91 the checked kernels were selected only by the arithmetic statement's phrase, so
      *> `IF A * A > 5` wrapped silently (item 179 (1) documents the wrap for the checking-OFF case only) and a
      *> zero divisor in a condition returned 0.
      *> WHAT STILL LEAVES THE NATIVE INTERMEDIATE: a SUM at the top of the Int128 carrier. S holds
      *> HIGHEST-ALGEBRAIC of PIC S9(19) COMP-5, 2^127 - 1 (15.43.4 r2, DOC-A.1-208), so S + 1 is a value no
      *> Int128 intermediate holds, and every overflowing leg below adds to it (the checked AddChecked kernel).
      *> A PRODUCT never leaves it (kb/Work PB1143, PB3538): A = 10^20 - 1, A * A is about 10^40 and is formed
      *> exactly (the 256-bit lane, the SDIDI past 77 digits), and so is the product of two FUNCTION ABS(A)
      *> values - an operand with no digit bound of its own is bounded by its Int128 carrier - so R7 and R8 are
      *> simply TRUE. (This golden used to make the ABS product overflow through a checked Int128 multiply at
      *> the summed scale, which PB3538 removed: it raised for the SCALE, not the value.)
       >>TURN EC-SIZE-OVERFLOW EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB91NOVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(20) VALUE 99999999999999999999.
       01 S PIC S9(19) COMP-5.
       01 Z PIC 9 VALUE 0.
       01 R PIC 9(5) VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW EC-SIZE-ZERO-DIVIDE.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(S) TO S.
           DISPLAY "R1".
           IF S + 1 > 5
               DISPLAY "GT" ELSE DISPLAY "LE" END-IF.
           DISPLAY "R2".
           IF 5 / Z > 1 DISPLAY "GT2" ELSE DISPLAY "LE2" END-IF.
           DISPLAY "R3".
           DISPLAY "V=" FUNCTION ABS(S + 1).
           DISPLAY "R4".
           PERFORM
               IF S + 1 + 1 > 5
                   DISPLAY "GT3" END-IF
           WHEN EC-SIZE-OVERFLOW
               DISPLAY "WHEN=" FUNCTION EXCEPTION-STATUS
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "R5".
           COMPUTE R = S + 1
               ON SIZE ERROR DISPLAY "PHRASE=" FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "NOSIZE"
           END-COMPUTE.
           DISPLAY "R6 R=" R.
           IF A - 1 > 5 DISPLAY "STILL-FINE" END-IF.
           DISPLAY "R7".
           IF A * A > 5 DISPLAY "EXACT-GT" ELSE DISPLAY "EXACT-LE" END-IF.
           DISPLAY "R8".
           IF FUNCTION ABS(A) * FUNCTION ABS(A) > 5 DISPLAY "UNBOUNDED-GT" ELSE DISPLAY "UNBOUNDED-LE" END-IF.
           STOP RUN.
*>--- test
*> id: pb74_sdidi_store_size_error
*> rules: [GR-14.7.5-3, GR-14.7.5-7]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> PB74 - the SDIDI final transfer under ON SIZE ERROR / EC-SIZE checking (ISO 14.7.5). Case 3: "if,
      *> after radix point alignment and any applicable rounding specifications, the result of an arithmetic
      *> statement is further from zero than permitted for the associated resultant data item" the size
      *> error condition exists; storing rule 1: the resultant items REMAIN UNCHANGED and control goes to the
      *> imperative; no-phrase rule 4 names the condition EC-SIZE-TRUNCATION. The defect: CobolDec.ToUnscaled's
      *> widening arm kept "only the digits a <=38-digit store could use" - 0 for 10**100 - and
      *> TryStore(CobolDec) capacity-checked THAT 0, so 10 ** 100 into PIC 9(5) ran NOT ON SIZE ERROR and
      *> overwrote the receiver with 0. The checked transfer (ToUnscaledChecked) now raises; the unchecked
      *> MOVE/no-phrase transfer keeps its low-order-digit disposition.
      *> P100/P40/P37/PE100/PF40: overflow legs - SE fires and X5 / Y5 / ED keep their prior contents.
      *> P30: the control that always worked (10**30 fits Int128 at ws 0 and trips the capacity check).
      *> P4: a fitting value takes NOT ON SIZE ERROR and stores. PROH: a ROUNDED MODE PROHIBITED inexact
      *> transfer to an EDITED receiver latches EC-SIZE-TRUNCATION (14.7.4.3 r7) - it latched the default
      *> EC-SIZE-OVERFLOW; ECOV: the case-3 overflow latches EC-SIZE-TRUNCATION (no-phrase rule 4).
      >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB74SDSTORE.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X5   PIC 9(5) VALUE 12345.
       01 Y5   PIC 9(5)V99 VALUE 12345.67.
       01 ED   PIC ZZZZ9.99 VALUE 4.5.
       PROCEDURE DIVISION.
           COMPUTE X5 = 10 ** 100
               ON SIZE ERROR DISPLAY "P100=SE X5=" X5
               NOT ON SIZE ERROR DISPLAY "P100=NOSE X5=" X5
           END-COMPUTE.
           COMPUTE X5 = 10 ** 40
               ON SIZE ERROR DISPLAY "P40=SE X5=" X5
               NOT ON SIZE ERROR DISPLAY "P40=NOSE X5=" X5
           END-COMPUTE.
           COMPUTE X5 = 10 ** 30
               ON SIZE ERROR DISPLAY "P30=SE X5=" X5
               NOT ON SIZE ERROR DISPLAY "P30=NOSE X5=" X5
           END-COMPUTE.
           COMPUTE Y5 = 10 ** 37
               ON SIZE ERROR DISPLAY "P37=SE Y5=" Y5
               NOT ON SIZE ERROR DISPLAY "P37=NOSE Y5=" Y5
           END-COMPUTE.
           COMPUTE ED = 10 ** 100
               ON SIZE ERROR DISPLAY "PE100=SE ED=" ED
               NOT ON SIZE ERROR DISPLAY "PE100=NOSE ED=" ED
           END-COMPUTE.
           COMPUTE X5 = FUNCTION NUMVAL-F("1E+40")
               ON SIZE ERROR DISPLAY "PF40=SE X5=" X5
               NOT ON SIZE ERROR DISPLAY "PF40=NOSE X5=" X5
           END-COMPUTE.
           COMPUTE X5 = 10 ** 4
               ON SIZE ERROR DISPLAY "P4=SE X5=" X5
               NOT ON SIZE ERROR DISPLAY "P4=NOSE X5=" X5
           END-COMPUTE.
           COMPUTE ED ROUNDED MODE IS PROHIBITED = 0.355
               ON SIZE ERROR DISPLAY "PROH=" FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "PROH=NOSE"
           END-COMPUTE.
           DISPLAY "ED=" ED.
           COMPUTE Y5 = 10 ** 60
               ON SIZE ERROR DISPLAY "ECOV=" FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "ECOV=NOSE"
           END-COMPUTE.
           STOP RUN.
       END PROGRAM PB74SDSTORE.
*>--- test
*> id: highest_algebraic_comp5_unsigned
*> rules: [GR-14.7.5-5, DOC-A.1-179, DOC-A.1-208]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work R10 (Phase-B F73/F74/F75) - unsigned COMP-5 carriers own the full container range.
      *> Derived from ISO/IEC 1989:2023:
      *>   15.43.4 r2 - HIGHEST-ALGEBRAIC returns "the positive algebraic value of greatest finite
      *>                magnitude that may be represented in argument-1"; the 15.43.4 NOTE table's
      *>                BINARY-CHAR UNSIGNED row (+255 on an 8-bit container) fixes the container-range
      *>                reading for the fixed-width binary usages, and COMP-5's documented representation
      *>                (CONFORMANCE.md DOC-A.1-208, kb/Work R10) is the same full-container rule:
      *>                8-byte (10-18 digits) -> 2^64-1; 16-byte (19-31 digits) -> 2^128-1 unsigned,
      *>                2^127-1 signed (LOWEST -2^127, 15.58.4 r2).
      *>   14.9.25.4 GR6d2b - an unsigned receiver stores the absolute value, no operational sign.
      *>   14.7.5 - the size error condition. F74's shift-mask bug collapsed the 16-byte container
      *>                range to [0,1) unsigned / empty signed, so EVERY checked 16-byte store reported
      *>                size error; the fixed boundary fires only genuinely (at the max: ADD 1 = SIZE,
      *>                SUBTRACT 1 = NOSIZE). The documented native intermediate is Int128
      *>                (8.8.1.3 implementor-defined; CONFORMANCE.md): reading an operand beyond it
      *>                raises the size error condition rather than silently wrapping.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10COMP5U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W18   PIC 9(18) COMP-5.
       01 W19   PIC 9(19) COMP-5.
       01 S19   PIC S9(19) COMP-5.
       01 BIG20 PIC 9(20).
       01 R31   PIC 9(31).
       01 R31B  PIC 9(31).
       PROCEDURE DIVISION.
      *> F75: the 8-byte unsigned container max survives its own storage and a 20-digit receiver.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(W18) TO W18
           MOVE W18 TO BIG20
           DISPLAY "W18-MAX=" BIG20
      *> F73: the 16-byte unsigned container max folds (2^128-1, a 39-digit synthesized literal),
      *> stores, and truncates mod 10^31 into a 31-digit receiver.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(W19) TO R31
           DISPLAY "W19-MOD31=" R31
      *> The UInt128 carrier round trip: the fold stored into the item itself and read back out.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(W19) TO W19
           MOVE W19 TO R31B
           IF R31B = R31 DISPLAY "W19-ROUNDTRIP=OK"
              ELSE DISPLAY "W19-ROUNDTRIP=BAD " R31B END-IF
      *> The unsigned-wide relation compares the full range (never the Int128 arithmetic funnel).
           IF W19 = FUNCTION HIGHEST-ALGEBRAIC(W19) DISPLAY "W19-EQ=OK"
              ELSE DISPLAY "W19-EQ=BAD" END-IF
      *> F74: the 16-byte signed SIZE ERROR boundary is genuine - out of range one past the max,
      *> in range one under it, out of range one under the LOWEST fold.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(S19) TO S19
           ADD 1 TO S19
             ON SIZE ERROR DISPLAY "S19-ADD1=SIZE"
             NOT ON SIZE ERROR DISPLAY "S19-ADD1=NOSIZE"
           END-ADD
           SUBTRACT 1 FROM S19
             ON SIZE ERROR DISPLAY "S19-SUB1=SIZE"
             NOT ON SIZE ERROR DISPLAY "S19-SUB1=NOSIZE"
           END-SUBTRACT
           MOVE FUNCTION LOWEST-ALGEBRAIC(S19) TO S19
           SUBTRACT 1 FROM S19
             ON SIZE ERROR DISPLAY "S19-LOWSUB=SIZE"
             NOT ON SIZE ERROR DISPLAY "S19-LOWSUB=NOSIZE"
           END-SUBTRACT
      *> The documented Int128 intermediate: arithmetic on an operand beyond it (the item holds
      *> 2^128-1 here) raises the size error condition - loud, never a wrap.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(W19) TO W19
           ADD 1 TO W19
             ON SIZE ERROR DISPLAY "W19-ADD1=SIZE"
             NOT ON SIZE ERROR DISPLAY "W19-ADD1=NOSIZE"
           END-ADD
           GOBACK.
END PROGRAM R10COMP5U.
