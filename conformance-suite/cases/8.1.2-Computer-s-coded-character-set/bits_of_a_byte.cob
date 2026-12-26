*>--- conformance-case
*> id: bits_of_a_byte
*> rules: [GR-8.1.2-p8, 2002-RV-15.12.3-4, 2014-RV-15.13.3-4,
*>    RV-15.14.4-4, GR-13.18.1.4-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.1.2 p8: "The implementor shall specify the number of bits in a byte for each supported computer." The number is the
*> implementor's, but it is one number: B, the most bits that BYTE-LENGTH finds in one byte, is the number in each further byte
*> too, since BYTE-LENGTH rounds a part of a byte to a whole one (§2023:15.14.4 RV4). BITS has N bits (§2023:15.14.4 RV2b), so
*> its length in bytes is 1 up to B bits, 2 from B + 1 to 2B, 3 from 2B + 1 to 3B and 4 at 3B + 1. B is
*> compared and never shown.
*> Fails if the bytes do not all have the same number of bits, or if bits are given whole bytes or characters of their own.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8BIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(4) VALUE 1.
01 B PIC 9(4) VALUE 0.
01 BYTES PIC 9(4).
01 E PIC Z9.
01 BITS.
   05 BT PIC 1 USAGE BIT OCCURS 1 TO 256 TIMES DEPENDING ON N.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM VARYING N FROM 1 BY 1 UNTIL N > 64 OR FUNCTION BYTE-LENGTH(BITS) > 1
        MOVE N TO B
    END-PERFORM
    IF B > 1 DISPLAY "A BYTE HAS MORE THAN ONE BIT" ELSE DISPLAY "NO BYTE OF BITS" END-IF
    MOVE B TO N
    PERFORM SHOW-BYTES
    COMPUTE N = B + 1
    PERFORM SHOW-BYTES
    COMPUTE N = 2 * B
    PERFORM SHOW-BYTES
    COMPUTE N = 2 * B + 1
    PERFORM SHOW-BYTES
    COMPUTE N = 3 * B
    PERFORM SHOW-BYTES
    COMPUTE N = 3 * B + 1
    PERFORM SHOW-BYTES
    STOP RUN.
SHOW-BYTES.
    COMPUTE BYTES = FUNCTION BYTE-LENGTH(BITS)
    MOVE BYTES TO E
    DISPLAY "BYTES " E.
