*>--- conformance-case
*> id: ord_max_min_by_the_sequence_in_force
*> rules: [RV-15.71.4-2, RV-15.72.4-2, RV-15.72.4-3, 2014-RV-15.66.3-2,
*>    2014-RV-15.67.3-2, 2002-RV-15.58.3-2, 2002-RV-15.59.3-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The comparisons of ORD-MAX and ORD-MIN are those of a relation
*> condition (§2023:15.71.4 RV2, §2023:15.72.4 RV2): numeric operands by
*> their algebraic value, alphanumeric ones by the alphanumeric and
*> national ones by the national program collating sequence, the shorter
*> one extended with spaces.
*> Both alphabets put C before B before A, and the space after them, so A
*> has the greatest position of the three letters. By the usual order of
*> the letters ALNUM-MAX gives 3, ALNUM-MIN 2, NAT-MAX 2 and NAT-MIN 3.
*> EXTENDED: AB is less than A and a space, so a comparison of the common
*> length gives 1. MIN-EXTENDED: for the same reason AB, the second, is the
*> least; the shorter one, or the first of two equal ones, is 1. NUMERIC: by the digits alone 3 and 3. The least value
*> of MIN-TIE occurs twice: the leftmost is 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. ORDSEQ.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AREV
    FOR NATIONAL IS NREV.
SPECIAL-NAMES.
    ALPHABET AREV FOR ALPHANUMERIC IS "C" "B" "A"
    ALPHABET NREV FOR NATIONAL IS N"C" N"B" N"A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 9.
01 X REDEFINES E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION ORD-MAX(-5 -2.5 -7)
    DISPLAY "NUMERIC-MAX " X
    COMPUTE E = FUNCTION ORD-MIN(-5 -7 -2.5)
    DISPLAY "NUMERIC-MIN " X
    COMPUTE E = FUNCTION ORD-MAX("B" "A" "C")
    DISPLAY "ALNUM-MAX   " X
    COMPUTE E = FUNCTION ORD-MIN("B" "A" "C")
    DISPLAY "ALNUM-MIN   " X
    COMPUTE E = FUNCTION ORD-MAX("AB" "A")
    DISPLAY "EXTENDED    " X
    COMPUTE E = FUNCTION ORD-MIN("A" "AB")
    DISPLAY "MIN-EXTENDED " X
    COMPUTE E = FUNCTION ORD-MAX(N"B" N"C" N"A")
    DISPLAY "NAT-MAX     " X
    COMPUTE E = FUNCTION ORD-MIN(N"B" N"C" N"A")
    DISPLAY "NAT-MIN     " X
    COMPUTE E = FUNCTION ORD-MIN("B" "C" "C")
    DISPLAY "MIN-TIE     " X
    STOP RUN.
