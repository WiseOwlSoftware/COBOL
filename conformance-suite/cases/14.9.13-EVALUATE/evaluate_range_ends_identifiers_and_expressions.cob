*>--- conformance-case
*> id: evaluate_range_ends_identifiers_and_expressions
*> rules: [FMT-14.9.13.2, 2014-FMT-14.9.12.1, 2002-FMT-14.8.12.1, 2002-GR-14.8.12.3-4,
*>    2014-GR-14.9.12.3-4, GR-14.9.13.4-4, 2002-SR-14.8.12.2-9, 2014-SR-14.9.12.2-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.13.2 (§2014:14.9.12.1, §2002:14.8.12.1): each end of a range is an identifier, a literal or an
*> arithmetic expression, and NOT may stand before the range.
*> B is 5 and C is 8.
*>   WHEN B THRU C            5 to 8
*>   WHEN B + 5 THRU C * 2    10 to 16
*>   WHEN NOT B THRU 17       below 5, for no value above 17 is tested
*>   WHEN NOT 4 THRU C        above 8
*> A compiler that admits only literals as the ends refuses the program; one that reads a range as its first end
*> gives a wrong phrase for 08, 09 and 16.
IDENTIFICATION DIVISION.
PROGRAM-ID. EREIE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 99.
01 A-X PIC XX.
01 B PIC 99 VALUE 5.
01 C PIC 99 VALUE 8.
PROCEDURE DIVISION.
M-P.
    MOVE 4 TO A PERFORM E-P
    MOVE 5 TO A PERFORM E-P
    MOVE 8 TO A PERFORM E-P
    MOVE 9 TO A PERFORM E-P
    MOVE 10 TO A PERFORM E-P
    MOVE 16 TO A PERFORM E-P
    MOVE 17 TO A PERFORM E-P
    STOP RUN.
E-P.
    MOVE A TO A-X
    EVALUATE A
        WHEN B THRU C
            DISPLAY A-X " IDENTIFIERS"
        WHEN B + 5 THRU C * 2
            DISPLAY A-X " EXPRESSIONS"
        WHEN NOT B THRU 17
            DISPLAY A-X " NOT IDENTIFIER THRU LITERAL"
        WHEN NOT 4 THRU C
            DISPLAY A-X " NOT LITERAL THRU IDENTIFIER"
        WHEN OTHER
            DISPLAY A-X " OTHER"
    END-EVALUATE.
