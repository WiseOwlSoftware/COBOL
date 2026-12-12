*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1606_fixed_sender_float_edited_formal
*> rules: [GR-14.2.3-9, GR-14.6.8.4-1, GR-14.9.25.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1606 (review round 1, finding R1-1) - 14.2.3 GR9: for a program with a program-specifier in the
      *> REPOSITORY paragraph of the activating runtime element, a BY CONTENT argument is moved into a record of the
      *> FORMAL's description ("otherwise, a MOVE statement"); here the formal is a FLOATING-POINT numeric-edited item.
      *> 14.6.8.4 rule 1 adjusts "the algebraic value of the sending operand" and rule 2 truncates by the PICTURE's editing
      *> rules, so a FIXED-POINT sender is edited by its own decimal digits - never by a binary64 image of them.
      *>
      *> HAND-DERIVED: PIC +9.9(16)E+99 holds a 17-digit significand.
      *>   V  PIC 9V9 0.3 is exactly 0.3 -> +3.0000000000000000E-01 (the same text a MOVE V TO FE edits).
      *>   W  PIC 9V99 0.07 is exactly 0.07 -> +7.0000000000000000E-02.
      *>   X  PIC 9V99 0.09, FUNCTION SQRT (X): the root is 0.3; a returned value is an implementor-defined approximation
      *>      whose WiseOwl COBOL image is its shortest round-trip decimal (docs/CONFORMANCE.md, section 3), 0.3, and a MOVE
      *>      edits it -> +3.0000000000000000E-01 (the binary64's expansion, 0.29999999999999998..., is the image of no
      *>      value the program wrote).
      *>      The same function value passed BY CONTENT to the float-edited formal (review round 2, finding R2-1) is the
      *>      sending operand of the same GR9 MOVE, so the formal holds the same +3.0000000000000000E-01.
      *>      MOVE FUNCTION SQRT (X) TO FE FE2: 14.9.25.4 GR1 writes the MOVE out as MOVE a TO temp / MOVE temp TO each
      *>      receiver, "where 'temp' is an intermediate result item provided by the implementor", so each receiver
      *>      holds what the single-receiver MOVE stores -> +3.0000000000000000E-01 twice (the binary64 intermediate is
      *>      the approximation it holds, never a float data item read by its exact value: it printed
      *>      +2.9999999999999998E-01 twice, the Linux landing gate's red on pb370_move_function_value_digits).
      *>   FH FLOAT-LONG 0.5 is exactly 0.5 -> +5.0000000000000000E-01.
      *>   F3 FLOAT-LONG 0.3 IS the binary64 0.299999999999999988897769753748..., a floating-point DATA ITEM read by its
      *>      exact value (the PB1606 rule): truncated to 17 digits -> +2.9999999999999998E-01.
      *> Each leg can fail on its own.
      *> kb/Work PB2103 - ISO 12.3.8.3 SR14: PB1606P's definition FOLLOWS the REPOSITORY paragraph, so it is not "a
      *> program definition specified previously in this compilation group"; the program prototype definition ahead of
      *> every other unit (10.6.2 SR1) is the specifier's details (12.3.8.4 GR10 b)).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1606P IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 L    PIC +9.9(16)E+99.
PROCEDURE DIVISION USING L.
END PROGRAM PB1606P.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB1606M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM PB1606P.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V    PIC 9V9 VALUE 0.3.
01 W    PIC 9V99 VALUE 0.07.
01 X    PIC 9V99 VALUE 0.09.
01 FH   USAGE FLOAT-LONG VALUE 0.5.
01 F3   USAGE FLOAT-LONG VALUE 0.3.
01 FE   PIC +9.9(16)E+99.
01 FE2  PIC +9.9(16)E+99.
PROCEDURE DIVISION.
MAIN.
    MOVE V TO FE
    DISPLAY "MOVE V=" FE
    CALL PB1606P USING BY CONTENT V
    CALL PB1606P USING BY CONTENT W
    MOVE FUNCTION SQRT (X) TO FE
    DISPLAY "MOVE SQRT=" FE
    MOVE FUNCTION SQRT (X) TO FE FE2
    DISPLAY "MOVE SQRT TWO=" FE " " FE2
    CALL PB1606P USING BY CONTENT FUNCTION SQRT (X)
    CALL PB1606P USING BY CONTENT FH
    CALL PB1606P USING BY CONTENT F3
    STOP RUN.
END PROGRAM PB1606M.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB1606P.
DATA DIVISION.
LINKAGE SECTION.
01 L    PIC +9.9(16)E+99.
PROCEDURE DIVISION USING L.
MAIN.
    DISPLAY "CALL=" L
    GOBACK.
END PROGRAM PB1606P.
*>--- test
*> id: pb3829_float_edited_small_magnitude
*> rules: [GR-14.6.8.4-1, GR-14.6.8.4-2, GR-14.7.4.3-2, GR-14.7.4.3-4, GR-14.7.4.3-8, GR-14.7.4.3-9, GR-14.9.8.4-2, RV-15.69.4-2]
*> accept: [2014]
*> portable: unverified
*>---
*> kb/Work PB3829's sweep: a float function's returned value, or a native power, stored into a FLOATING-POINT
*> numeric-edited receiver keeps every significant digit until the receiver's own store.
*> 14.6.8.4 1): "If the algebraic value of the sending operand is not zero, the exponent and significand of the value
*> are adjusted such that the most significant digit of the significand is not zero." so the four-digit significand of
*> FE (PIC +9.999E+99) holds the value's FIRST four significant digits, however small the value; 14.7.4.3 rounds
*> that significand at its last digit (2) no phrase = TRUNCATION, 4) ROUNDED, 8) TOWARD-GREATER, 9) TOWARD-LESSER).
*> Every leg, from the value:
*>   SQRT(1.5241383936E-24) = 1.23456E-12 (1.23456 squared is 1.5241383936): +1.234E-12, ROUNDED +1.235E-12, and the
*>     same through `+ 0`.
*>   2 ** -40 = 9.094947017729282...E-13: +9.094E-13, ROUNDED +9.095E-13.
*>   ATAN(1.2341E-11) = 1.2340999...E-11 (atan x = x - x**3/3 + ...): TOWARD-GREATER +1.235E-11.
*>   ATAN(1.2349E-11) = 1.2348999...E-11: TOWARD-LESSER +1.234E-11.
*>   ACOS(-1) = 3.14159265...: ROUNDED +3.142E+00 (past pi: 15.8.4 1) bounds the returned value, not the store).
*>   NUMVAL-F("1.5E-12"), the approximation of 1.5E-12 (15.69.4 2)): +1.500E-12.
*> WHY EACH LEG CAN FAIL: a landing that quantizes the value at a fixed working scale before the mask normalizes it
*> (nine places, the defect the sweep removed) prints +0.000E+00 for the SQRT, power, ATAN and NUMVAL-F legs (every one of
*> them below 1E-9); a clamp to the codomain prints +3.141E+00.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3829FLTEDIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FE PIC +9.999E+99.
PROCEDURE DIVISION.
           COMPUTE FE = FUNCTION SQRT(1.5241383936E-24)
           DISPLAY "SQRT    " FE
           COMPUTE FE ROUNDED = FUNCTION SQRT(1.5241383936E-24)
           DISPLAY "SQRT-R  " FE
           COMPUTE FE ROUNDED = FUNCTION SQRT(1.5241383936E-24) + 0
           DISPLAY "SQRT-R0 " FE
           COMPUTE FE = 2 ** -40
           DISPLAY "POW     " FE
           COMPUTE FE ROUNDED = 2 ** -40
           DISPLAY "POW-R   " FE
           COMPUTE FE ROUNDED MODE TOWARD-GREATER = FUNCTION ATAN(0.000000000012341)
           DISPLAY "ATAN-TG " FE
           COMPUTE FE ROUNDED MODE TOWARD-LESSER = FUNCTION ATAN(0.000000000012349)
           DISPLAY "ATAN-TL " FE
           COMPUTE FE ROUNDED = FUNCTION ACOS(-1)
           DISPLAY "ACOS-R  " FE
           COMPUTE FE = FUNCTION NUMVAL-F("1.5E-12")
           DISPLAY "NUMVALF " FE
           GOBACK.
END PROGRAM PB3829FLTEDIT.
*>--- test
*> id: pb1606_float_sender_exact_value
*> rules: [GR-14.6.8.4-1, GR-14.7.4.3-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1606 - a floating-point data item SENDING into a FLOATING-POINT numeric-edited receiver is read by its
      *> EXACT algebraic value, the manner every float-to-fixed landing uses (docs/CONFORMANCE.md, section 3, kb/Work PB623):
      *> 14.6.8.4 rule 1 adjusts "the algebraic value of the sending operand" and rule 2 truncates by the PICTURE's
      *> editing rules; 14.7.4.3 rule 7: "If the PROHIBITED phrase is specified, and the arithmetic value cannot be
      *> represented exactly in the resultant identifier, the EC-SIZE-TRUNCATION exception condition is set to exist,
      *> the size error condition exists, and the content of the resultant identifier is unchanged."
      *> It used to be read through its shortest decimal image, so a double that is not its decimal spelling passed for it.
      *>
      *> HAND-DERIVED: FE PIC +9.99E+99 holds a three-digit significand. The double nearest 0.1 is
      *> 0.1000000000000000055511151231257827..., which three digits cannot hold exactly: PROHIBITED is the size error
      *> condition and FE keeps +1.50E+00 (a shortest-decimal read called 0.1 exact and stored +1.00E-01). 0.5 is exact:
      *> +5.00E-01. The double nearest 0.29 is 0.28999999999999998001598555674718...: truncated to three digits
      *> +2.89E-01 (no ROUNDED phrase is TRUNCATION, 14.7.4.3 rule 2; a MOVE truncates, 14.6.8.4 rule 2), ROUNDED
      *> +2.90E-01 (nearest, rule 4).
      *> Each leg can fail on its own.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1606F.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F1   USAGE FLOAT-LONG VALUE 0.1.
01 FH   USAGE FLOAT-LONG VALUE 0.5.
01 F29  USAGE FLOAT-LONG VALUE 0.29.
01 FE   PIC +9.99E+99 VALUE 1.5E0.
PROCEDURE DIVISION.
MAIN.
    COMPUTE FE ROUNDED MODE IS PROHIBITED = F1
        ON SIZE ERROR DISPLAY "PROHIBITED-0.1=SIZE-ERROR"
        NOT ON SIZE ERROR DISPLAY "PROHIBITED-0.1=OK"
    END-COMPUTE
    DISPLAY "UNCHANGED=" FE
    COMPUTE FE ROUNDED MODE IS PROHIBITED = FH
        ON SIZE ERROR DISPLAY "PROHIBITED-0.5=SIZE-ERROR"
        NOT ON SIZE ERROR DISPLAY "PROHIBITED-0.5=OK"
    END-COMPUTE
    DISPLAY "HALF=" FE
    COMPUTE FE = F29
    DISPLAY "TRUNCATED=" FE
    COMPUTE FE ROUNDED = F29
    DISPLAY "ROUNDED=" FE
    MOVE F29 TO FE
    DISPLAY "MOVED=" FE
    GOBACK.
END PROGRAM PB1606F.
