*>--- conformance-case
*> id: packed_decimal_digits_have_less_than_a_byte
*> rules: [2002-GR-13.16.58.3-10, 2014-GR-13.18.60.3-10, GR-13.18.60.4-11,
*>    2002-RV-15.39.3-3, 2014-RV-15.46.3-3, RV-15.50.4-3]
*> accept: {from: 2002}
*> requires: [A.3-23]
*> source-format: free
*>---
*> §2023:13.18.60.4 GR11: "The USAGE PACKED-DECIMAL clause specifies that a
*> radix of 10 is used to represent a numeric item in the storage of the
*> computer. Furthermore, this clause specifies that each digit position
*> shall occupy the minimum possible configuration in computer storage."
*> "Sufficient computer storage shall be allocated". The rule is GR10 of
*> §2014:13.18.60.3 and §2002:13.16.58.3.
*> A digit of radix 10 needs four bits and not a byte: the item of 15
*> digits has fewer bytes than the item of usage display with the same
*> picture. It keeps all its digits.
*> Each digit has a position, so 18 digits of four bits have at least 9
*> bytes. A binary number (radix 2) of 18 digits fits in 8.
*> FUNCTION LENGTH gives the length "in alphanumeric character positions"
*> (§2023:15.50.4 RV3): as many positions, of the size of C, as the bytes of
*> the item need, and not its 15 digits.
IDENTIFICATION DIVISION.
PROGRAM-ID. PACKEDSZ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  P PIC S9(15) USAGE PACKED-DECIMAL.
01  D PIC S9(15) USAGE DISPLAY.
01  C PIC X.
01  E PIC -(15)9.
01  Q PIC 9(18) USAGE PACKED-DECIMAL.
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION BYTE-LENGTH (P) < FUNCTION BYTE-LENGTH (D)
        DISPLAY "FEWER BYTES THAN DIGITS"
    ELSE
        DISPLAY "A BYTE FOR EACH DIGIT"
    END-IF
    MOVE -999999999999999 TO P
    MOVE P TO E
    DISPLAY "[" E "]"
    IF FUNCTION BYTE-LENGTH (Q) < 9
        DISPLAY "NO POSITION FOR EACH DIGIT"
    ELSE
        DISPLAY "A POSITION FOR EACH DIGIT"
    END-IF
    IF FUNCTION LENGTH (P) * FUNCTION BYTE-LENGTH (C)
          >= FUNCTION BYTE-LENGTH (P)
        AND (FUNCTION LENGTH (P) - 1) * FUNCTION BYTE-LENGTH (C)
          < FUNCTION BYTE-LENGTH (P)
        DISPLAY "LENGTH IS THAT OF THE STORAGE"
    ELSE
        DISPLAY "LENGTH IS NOT THAT OF THE STORAGE"
    END-IF
    STOP RUN.
