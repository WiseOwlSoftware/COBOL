*>--- conformance-case
*> id: pb253_prose_float_standard_container
*> rules: [RV-15.89.4-1]
*> accept: [2002]
*> requires: [2002-B.3-5]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB253, the 2002 edge: under ARITHMETIC IS STANDARD (§2002:11.8) the returned value of a numeric
      *> function "is contained in a temporary standard intermediate data item" (§2002:15.3.1), a decimal item
      *> of 32 digits (§2002:8.8.1.3.1.1), never a binary floating-point value.
      *>
      *> DERIVATION. TINY is the exact scale-20 value 1E-20. For that argument sin x = x - x**3/6 and
      *> tan x = x + x**3/3 with |x**3/3| ~ 3.3E-61, some 40 decades below x, so the 32-digit approximation of
      *> either (§2002:15.67.3 RV1) is 1E-20 or, for the sine truncated, 32 nines times 1E-52; both round to
      *> 1E-20 at 31 digits. A comparison rounds the standard intermediate to 31 digits
      *> (§2002:8.8.1.3.1.3 GR1), so SIN(TINY) and TAN(TINY) each compare EQUAL to 0.00000000000000000001.
      *> COMPUTE T2 = SIN(TINY) rounds to 31 digits on the store (§2002:8.8.1.3.1.3 GR3), so T2 holds 1E-20 and
      *> compares EQUAL to TINY. The values are compared, not displayed: the DISPLAY form of a function value
      *> and of a signed scaled item is the implementor's conversion (§2002:14.8.10.3 GR1).
      *> The two float channels receive the same returned value (§2002:15.3.1: "the returned value is the same
      *> for all instances of a given function within a single execution of the runtime element so long as the
      *> value and order of the arguments, the collating sequence, and the locale are unchanged"), so FL = FL2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB253ST.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TINY PIC SV9(20) VALUE 0.00000000000000000001.
       01 T2   PIC SV9(20).
       01 FL   USAGE FLOAT-LONG.
       01 FL2  USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN.
           IF FUNCTION SIN(TINY) = 0.00000000000000000001
               DISPLAY "SIN-T EQUAL"
           ELSE
               DISPLAY "SIN-T UNEQUAL"
           END-IF
           IF FUNCTION TAN(TINY) = 0.00000000000000000001
               DISPLAY "TAN-T EQUAL"
           ELSE
               DISPLAY "TAN-T UNEQUAL"
           END-IF
           COMPUTE T2 = FUNCTION SIN(TINY)
           IF T2 = TINY
               DISPLAY "SIN-COMP EQUAL"
           ELSE
               DISPLAY "SIN-COMP UNEQUAL"
           END-IF
           MOVE FUNCTION SIN(TINY) TO FL
           COMPUTE FL2 = FUNCTION SIN(TINY)
           IF FL = FL2
               DISPLAY "FLOAT-CHANNEL-AGREES"
           ELSE
               DISPLAY "FLOAT-CHANNEL-DIFFERS"
           END-IF
           STOP RUN.
