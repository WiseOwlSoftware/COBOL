*>--- conformance-case
*> id: algebraic_extremes_by_the_description
*> rules: [RV-15.43.4-2, RV-15.58.4-2, 2014-RV-15.39.3-2, 2014-RV-15.54.3-2,
*>    2014-RV-15.6-T22.48, 2002-RV-15.33.3-1, 2002-RV-15.46.3-1]
*> accept: {from: 2002}
*> requires: [A.3-15, A.3-16]
*> source-format: free
*>---
*> §2002:15.33.3 RV1 and 15.46.3 RV1, §2014:15.39.3 RV2 and 15.54.3 RV2,
*> §2023:15.43.4 RV2 and 15.58.4 RV2: the greatest and the lowest algebraic
*> value that argument-1 may represent. The items are those of the table in
*> the NOTE of each rule: S999, S9(4) BINARY, 99V9(3), $**,**9.99BCR,
*> $**,**9.99 and BINARY-CHAR, signed and unsigned; and a national item.
*> A BINARY-CHAR item holds at least the values between -128 and 128, or
*> below 256 without a sign, so those are written as limits.
*> Fails if an item with no sign has a negative lowest value, if the size
*> of a binary item is that of its storage, or if BINARY-CHAR is short.
*> S99PP holds -9900 to 9900 and SP9 holds -0.09 to 0.09: each P is a digit
*> position that holds zero. Fails if the positions P are left out (99, 0.9)
*> or counted twice (999900, 0.009).
IDENTIFICATION DIVISION.
PROGRAM-ID. ALGEXT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC S999.
01 B PIC S9(4) USAGE BINARY.
01 C PIC 99V9(3).
01 D PIC $**,**9.99BCR.
01 F PIC $**,**9.99.
01 N PIC -9.99 USAGE NATIONAL.
01 CS USAGE BINARY-CHAR SIGNED.
01 CU USAGE BINARY-CHAR UNSIGNED.
01 P PIC S99PP.
01 Q PIC SP9.
01 H PIC -(6)9.999.
01 L PIC -(6)9.999.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE H = FUNCTION HIGHEST-ALGEBRAIC(A)
    COMPUTE L = FUNCTION LOWEST-ALGEBRAIC(A)
    DISPLAY "SIGNED     " H L
    COMPUTE H = FUNCTION HIGHEST-ALGEBRAIC(B)
    COMPUTE L = FUNCTION LOWEST-ALGEBRAIC(B)
    DISPLAY "BINARY     " H L
    COMPUTE H = FUNCTION HIGHEST-ALGEBRAIC(C)
    COMPUTE L = FUNCTION LOWEST-ALGEBRAIC(C)
    DISPLAY "UNSIGNED   " H L
    COMPUTE H = FUNCTION HIGHEST-ALGEBRAIC(D)
    COMPUTE L = FUNCTION LOWEST-ALGEBRAIC(D)
    DISPLAY "EDITED, CR " H L
    COMPUTE H = FUNCTION HIGHEST-ALGEBRAIC(F)
    COMPUTE L = FUNCTION LOWEST-ALGEBRAIC(F)
    DISPLAY "EDITED     " H L
    COMPUTE H = FUNCTION HIGHEST-ALGEBRAIC(N)
    COMPUTE L = FUNCTION LOWEST-ALGEBRAIC(N)
    DISPLAY "NATIONAL   " H L
    COMPUTE H = FUNCTION HIGHEST-ALGEBRAIC(P)
    COMPUTE L = FUNCTION LOWEST-ALGEBRAIC(P)
    DISPLAY "SCALED UP  " H L
    COMPUTE H = FUNCTION HIGHEST-ALGEBRAIC(Q)
    COMPUTE L = FUNCTION LOWEST-ALGEBRAIC(Q)
    DISPLAY "SCALED DOWN" H L
    IF FUNCTION HIGHEST-ALGEBRAIC(CS) >= 127
        AND FUNCTION LOWEST-ALGEBRAIC(CS) <= -127
        DISPLAY "SIGNED CHAR"
    ELSE DISPLAY "SIGNED CHAR WRONG" END-IF
    IF FUNCTION HIGHEST-ALGEBRAIC(CU) >= 255
        AND FUNCTION LOWEST-ALGEBRAIC(CU) = 0
        DISPLAY "UNSIGNED CHAR"
    ELSE DISPLAY "UNSIGNED CHAR WRONG" END-IF
    STOP RUN.
