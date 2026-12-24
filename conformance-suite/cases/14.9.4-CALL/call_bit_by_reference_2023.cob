*>--- conformance-case
*> id: call_bit_by_reference_2023
*> rules: [SR-14.9.4.3-6]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.4.3 SR6: a bit data item passed by reference "shall be described such that it is aligned on a byte boundary and
*> that subscripting and the leftmost position in a reference modification of identifier-2 consist of only fixed-point numeric
*> literals or arithmetic expressions whose result is a positive integer, in which all operands are numeric literals".
*> Every form it allows: an item of level 01, an occurrence of an ALIGNED item with a literal subscript and with an expression
*> of literals, and a reference modification that starts at position 1, given as a literal and as an expression of literals.
*> Each callee, one for ALIGNED items and one for the others, takes four bits, reports whether they are 1010, and turns them into 0110.
*> Fails if the compiler refuses one of the forms, or if other bits are passed or come back.
IDENTIFICATION DIVISION.
PROGRAM-ID. BITREF23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 1(4) USAGE BIT VALUE B"1010".
01 G.
   05 T PIC 1(4) USAGE BIT ALIGNED OCCURS 3.
01 M PIC 1(6) USAGE BIT VALUE B"101011".
PROCEDURE DIVISION.
MAIN-P.
    MOVE B"0000" TO T(1) MOVE B"1010" TO T(2) MOVE B"1010" TO T(3)
    CALL "BITREF23T" AS NESTED USING BY REFERENCE B
    IF B = B"0110" DISPLAY "B CHANGED" ELSE DISPLAY "B WRONG" END-IF
    CALL "BITREF23S" AS NESTED USING BY REFERENCE T(2)
    CALL "BITREF23S" AS NESTED USING T(1 + 2)
    IF T(1) = B"0000" AND T(2) = B"0110" AND T(3) = B"0110" DISPLAY "T CHANGED" ELSE DISPLAY "T WRONG" END-IF
    CALL "BITREF23T" AS NESTED USING BY REFERENCE M(1:4)
    IF M = B"011011" DISPLAY "M CHANGED" ELSE DISPLAY "M WRONG" END-IF
    MOVE B"101011" TO M
    CALL "BITREF23T" AS NESTED USING BY REFERENCE M(3 - 2:4)
    IF M = B"011011" DISPLAY "M CHANGED" ELSE DISPLAY "M WRONG" END-IF
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. BITREF23S.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 1(4) USAGE BIT ALIGNED.
PROCEDURE DIVISION USING L.
    IF L = B"1010" DISPLAY "RECEIVED" ELSE DISPLAY "OTHER BITS" END-IF
    MOVE B"0110" TO L
    GOBACK.
END PROGRAM BITREF23S.
IDENTIFICATION DIVISION.
PROGRAM-ID. BITREF23T.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 1(4) USAGE BIT.
PROCEDURE DIVISION USING L.
    IF L = B"1010" DISPLAY "RECEIVED" ELSE DISPLAY "OTHER BITS" END-IF
    MOVE B"0110" TO L
    GOBACK.
END PROGRAM BITREF23T.
END PROGRAM BITREF23.
