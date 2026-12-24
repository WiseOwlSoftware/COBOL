*>--- conformance-case
*> id: ord_of_a_national_argument_in_the_program_sequence
*> rules: [2002-RV-15.57.3-2, 2002-GR-12.2.5.3-9, 2014-RV-15.65.3-2, 2014-GR-12.3.5.3-9]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:15.57.3 RV2 and §2014:15.65.3 RV2: "If the class of argument-1 is national, the returned value is the ordinal
*> position of argument-1 in the current national program collating sequence." That sequence is REV-NAT, whose literal
*> gives C, B and A the first three positions, so ORD returns 1, 2 and 3 for them. A compiler that takes the position in the
*> alphanumeric sequence, or in the native national one, or that counts from 0, displays other numbers. They are
*> displayed through an edited item.
IDENTIFICATION DIVISION.
PROGRAM-ID. ORDNATPS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE FOR NATIONAL IS REV-NAT.
SPECIAL-NAMES.
    ALPHABET REV-NAT FOR NATIONAL IS N"CBA".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N-A PIC N VALUE N"A".
01 N-B PIC N VALUE N"B".
01 N-C PIC N VALUE N"C".
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION ORD(N-A) TO E
    DISPLAY "A " E
    MOVE FUNCTION ORD(N-B) TO E
    DISPLAY "B " E
    MOVE FUNCTION ORD(N-C) TO E
    DISPLAY "C " E
    STOP RUN.
