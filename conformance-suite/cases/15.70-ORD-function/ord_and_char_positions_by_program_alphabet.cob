*>--- conformance-case
*> id: ord_and_char_positions_by_program_alphabet
*> rules: [FMT-15.70.2, RV-15.70.1-p1, RV-15.70.4-1, RV-15.6-T21.64,
*>    FMT-15.15.2, AR-15.15.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The program collating sequence puts Z, Y and X in the places 1, 2
*> and 3, against the order of every usual character set, and the
*> national one N"B", N"A" and N"C".
*> §2023:15.70.4 RV1: ORD of an alphanumeric or alphabetic argument is
*> its place in the alphanumeric sequence; Table 21 also gives a
*> national argument, whose place is that in the national one.
*> §2023:15.15.3 AR1: CHAR takes an integer, here a literal and an
*> integer function.
*> Fails if ORD or CHAR counts in the native sequence, or from 0.
IDENTIFICATION DIVISION.
PROGRAM-ID. ORDPLACE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE IS BACK-SEQ NAT-SEQ.
SPECIAL-NAMES.
    ALPHABET BACK-SEQ IS "Z" "Y" "X"
    ALPHABET NAT-SEQ FOR NATIONAL IS N"B" N"A" N"C".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ALPHA PIC A VALUE "Y".
01 ALNUM PIC X VALUE "X".
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION ORD("Z") TO E
    DISPLAY "ORD OF Z " E
    MOVE FUNCTION ORD(ALPHA) TO E
    DISPLAY "ORD OF Y " E
    MOVE FUNCTION ORD(ALNUM) TO E
    DISPLAY "ORD OF X " E
    MOVE FUNCTION ORD(N"A") TO E
    DISPLAY "ORD OF NATIONAL A " E
    DISPLAY "CHAR 1 " FUNCTION CHAR(1)
    DISPLAY "CHAR 2 " FUNCTION CHAR(FUNCTION ORD(ALPHA))
    DISPLAY "CHAR 3 " FUNCTION CHAR(3)
    DISPLAY "CHAR OF ORD " FUNCTION CHAR(FUNCTION ORD("Q"))
    STOP RUN.
