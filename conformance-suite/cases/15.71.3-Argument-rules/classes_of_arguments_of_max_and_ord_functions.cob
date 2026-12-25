*>--- conformance-case
*> id: classes_of_arguments_of_max_and_ord_functions
*> rules: [AR-15.71.3-1, AR-15.71.3-3, RV-15.71.4-3, AR-15.72.3-1,
*>    AR-15.72.3-3, AR-15.59.3-1, RV-15.59.4-3, RV-15.59.1-T1.2, RV-15.71.4-1, RV-15.72.4-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> MAX, ORD-MAX and ORD-MIN take arguments of the classes alphabetic,
*> alphanumeric, national and numeric, all of one class, except that
*> alphabetic and alphanumeric arguments mix. The alphabets put A, B, C
*> and a space in that order in both character sets, so a shorter
*> argument is filled with the greatest of them.
*> §2023:15.71.4 RV3: of two arguments equal to the greatest value the
*> leftmost gives the number. §2023:15.59.4 RV3: the value of MAX has
*> the size of the argument selected: B alone is greater than B C and
*> is one character long, C A B is three.
*> §2023:15.59.1: the maximum of an alphabetic and an alphanumeric
*> argument is alphanumeric. NATIONAL-OF takes it, and a numeric item
*> takes it, which takes no alphabetic value (§2023:14.9.25.3 Table
*> 16). The characters that an alphabet does not name follow those that
*> it names, so 42 is the greater there.
*> Fails if a mixed or a national list is refused, if a tie gives the
*> last position, or if MAX fills its value to one size.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGCLASS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE IS A-SEQ N-SEQ.
SPECIAL-NAMES.
    ALPHABET A-SEQ IS "A" "B" "C" " "
    ALPHABET N-SEQ FOR NATIONAL IS N"A" N"B" N"C" N" ".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AL PIC A(2) VALUE "BC".
01 AN PIC X(2) VALUE "CA".
01 NA PIC N(2) VALUE N"BC".
01 NU PIC S9(3) VALUE -7.
01 DG PIC X(2) VALUE "42".
01 N2 PIC 9(2).
01 NAT PIC N(2).
01 X2 PIC X(2).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION ORD-MAX(AL AN "AC") TO E
    DISPLAY "ORD-MAX MIXED    " E
    MOVE FUNCTION ORD-MIN(AL AN "AC") TO E
    DISPLAY "ORD-MIN MIXED    " E
    MOVE FUNCTION ORD-MAX(N"AA" NA N"BB") TO E
    DISPLAY "ORD-MAX NATIONAL " E
    MOVE FUNCTION ORD-MIN(N"BB" NA N"AA") TO E
    DISPLAY "ORD-MIN NATIONAL " E
    MOVE FUNCTION ORD-MAX(NU -9 -8) TO E
    DISPLAY "ORD-MAX NUMERIC  " E
    MOVE FUNCTION ORD-MIN(NU -9 -8) TO E
    DISPLAY "ORD-MIN NUMERIC  " E
    MOVE FUNCTION ORD-MAX(1 6 6.0 2 6) TO E
    DISPLAY "ORD-MAX TIE      " E
    MOVE FUNCTION ORD-MAX("A" "CA" AN "AB") TO E
    DISPLAY "ORD-MAX TIE      " E
    DISPLAY "MAX [" FUNCTION MAX(AL "B" "AAAA") "]"
    DISPLAY "MAX [" FUNCTION MAX(AL "CAB" "B") "]"
    MOVE FUNCTION LENGTH(FUNCTION MAX(NA N"B" N"AAAA")) TO E
    DISPLAY "LENGTH OF NATIONAL MAX " E
    MOVE FUNCTION LENGTH(FUNCTION MAX(NA N"CAB" N"B")) TO E
    DISPLAY "LENGTH OF NATIONAL MAX " E
    MOVE FUNCTION MAX(NU 5 3) TO E
    DISPLAY "MAX NUMERIC " E
    MOVE FUNCTION NATIONAL-OF(FUNCTION MAX(AL AN)) TO NAT
    MOVE FUNCTION DISPLAY-OF(NAT) TO X2
    DISPLAY "MAX MIXED [" X2 "]"
    MOVE FUNCTION MAX(AL DG) TO N2
    MOVE N2 TO E
    DISPLAY "MAX MIXED TO NUMERIC " E
    STOP RUN.
