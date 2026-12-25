*>--- conformance-case
*> id: subtract_composite_of_format_1
*> rules: [SR-14.9.44.3-1, 2014-SR-14.9.40.2-1]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: subtract_composite_of_format_1_control
*> source-format: free
*>---
*> §2023:14.9.44.3 SR1a (§2014:14.9.40.2 SR1a): under native arithmetic the
*> composite of operands of a format 1 SUBTRACT is made of all of the operands.
*> A (1 digit and 14 decimals) and B (18 digits) make 18 + 14 = 32 digits;
*> §2023:14.7.7 SR2 allows 31. The control has 13 decimals.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBCOMP1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9V9(14) VALUE 1.
01 B PIC 9(18) VALUE 7.
PROCEDURE DIVISION.
MAIN-P.
    SUBTRACT A FROM B *> <<
    IF B = 6 DISPLAY "OK" END-IF
    STOP RUN.
