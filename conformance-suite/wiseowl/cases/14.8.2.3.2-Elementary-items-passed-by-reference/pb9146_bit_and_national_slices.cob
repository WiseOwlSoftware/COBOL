*>--- conformance-case
*> id: pb9146_bit_and_national_slices
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> WiseOwl COBOL's reading (docs/conformance, D-RM1): the PICTURE clause of a slice is as many repetitions of the symbol of its
*> category as it has positions, so a slice conforms to an elementary formal parameter of its class, category, usage and length.
*> A slice of a national item is national and one of a bit item is a bit item, described with N(n) and 1(n).
*> DERIVATION: Z = N"abcdefg" gives "abc" and "de"; Y = 1010 0111 0110 0000 gives 1010 and, from position 9, 011. The method sets
*> the 8 positions of Y from the ninth to 1.
IDENTIFICATION DIVISION.
FUNCTION-ID. N9146BF.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC N ANY LENGTH.
01 B PIC N(2).
01 C PIC 1 USAGE BIT ANY LENGTH.
01 D PIC 1(3) USAGE BIT.
01 R PIC 9.
PROCEDURE DIVISION USING BY REFERENCE A B C D RETURNING R.
    DISPLAY A "|" B "|" C "|" D "|"
    MOVE 1 TO R
    GOBACK.
END FUNCTION N9146BF.
IDENTIFICATION DIVISION.
CLASS-ID. C9146B INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MB.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 1(8) USAGE BIT.
PROCEDURE DIVISION USING BY REFERENCE A.
    MOVE ALL B"1" TO A.
END METHOD MB.
END FACTORY.
END CLASS C9146B.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146BM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION N9146BF
    CLASS C9146B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Z PIC N(7) VALUE N"abcdefg".
01 Y PIC 1(16) USAGE BIT VALUE B"1010011101100000".
01 R PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION N9146BF (Z (1:3) Z (4:2) Y (1:4) Y (9:3)) TO R
    INVOKE C9146B "MB" USING Y (9:8)
    DISPLAY Y
    STOP RUN.
END PROGRAM N9146BM.
