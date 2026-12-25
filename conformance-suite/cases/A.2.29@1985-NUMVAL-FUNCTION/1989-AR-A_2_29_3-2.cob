      *>--- conformance-case
      *> id: 1989-AR-A_2_29_3-2
      *> rules: [1989-AR-A.2.29.3-2, 1989-AR-A.2.29.3-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.29.3 AR2 (THE NUMVAL FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> AR2: "The total number of digits in argument-1 must not exceed
      *> 18." It counts the digits of both sides of the decimal point:
      *> 18 before it, and 9 and 9. "The returned value is the numeric
      *> value represented by argument-1" (§1989:A.2.29.4 RV1), so no
      *> digit is lost; a value held in binary floating point loses the
      *> last ones.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMV18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-NUM  PIC 9(18).
       01  W-ARG  PIC X(20) VALUE "  123456789012345678".
       01  W-NUM-E PIC ZZZZZZZZZZZZZZZZZ9.
       01  W-DEC  PIC 9(9)V9(9).
       01  W-DEC-E PIC 9(9).9(9).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-NUM = FUNCTION NUMVAL (W-ARG).
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E.
           COMPUTE W-DEC = FUNCTION NUMVAL ("123456789.987654321").
           MOVE W-DEC TO W-DEC-E.
           DISPLAY W-DEC-E.
           STOP RUN.
