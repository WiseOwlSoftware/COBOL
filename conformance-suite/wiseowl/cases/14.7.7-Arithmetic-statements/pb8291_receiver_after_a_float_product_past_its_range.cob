*>--- conformance-case
*> id: pb8291_receiver_after_a_float_product_past_its_range
*> rules: [GR-14.7.7-4, 2014-GR-14.7.6-4, 2002-GR-14.6.6-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> Its MULTIPLY leg rests on the range of FLOAT-LONG and of the native
*> intermediate value, which are WiseOwl COBOL's.
*> The portable twin is
*> pb8291_receiver_after_a_size_error_of_the_initial_evaluation.
*> kb/Work PB8291. 2023:14.7.7 rule 4 (2014:14.7.6, 2002:14.6.6): the initial
*> evaluation of an arithmetic statement is done first, and "If the size
*> error condition is raised during the initial evaluation, none of the
*> resultant data items are changed and execution proceeds as indicated in"
*> the SIZE ERROR rules. "Item identification for the receiving data items is
*> done as each data item is accessed", which is after an initial evaluation
*> that raised none. So the function in the subscript of a receiver is not
*> activated when the quotient has a zero divisor or the product of two
*> floating-point items has no representation, wherever the receiver stands.
*>   DIVIDE INTO  the dividend is the receiver itself, and "Item
*>                identification for identifier-2 is done as each dividend is
*>                determined" (2023:14.9.12.4 GR4b, 2014:14.9.11.3 GR4b,
*>                2002:14.8.11.3 GR4b), before the quotient: it is activated.
*>   VALID        no size error: it is activated and each receiver is stored.
IDENTIFICATION DIVISION.
FUNCTION-ID. GIVESW.
DATA DIVISION.
LINKAGE SECTION.
01 N PIC 9.
01 R PIC 9.
PROCEDURE DIVISION USING N RETURNING R.
P1.
    DISPLAY "  ACTIVATED"
    MOVE N TO R
    GOBACK.
END FUNCTION GIVESW.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB8291W.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION GIVESW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TOTALS.
   05 A PIC 9(3) VALUE 1.
01 Z PIC 9 VALUE 0.
01 F USAGE FLOAT-LONG VALUE 1.0E+200.
01 TABLE-B.
   05 B PIC 9(3) OCCURS 3 VALUE 5.
PROCEDURE DIVISION.
P1.
    DISPLAY "COMPUTE"
    COMPUTE A B(GIVESW(2)) = 100 / Z
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
    END-COMPUTE
    DISPLAY "COMPUTE, SUBSCRIPT FIRST"
    COMPUTE B(GIVESW(2)) A = 100 / Z
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
    END-COMPUTE
    DISPLAY "DIVIDE GIVING"
    DIVIDE 100 BY Z GIVING B(GIVESW(2))
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
    END-DIVIDE
    DISPLAY "MULTIPLY GIVING"
    MULTIPLY F BY F GIVING B(GIVESW(2))
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
    END-MULTIPLY
    DISPLAY "UNCHANGED " TOTALS " " TABLE-B(4:3)
    DISPLAY "DIVIDE INTO"
    DIVIDE Z INTO B(GIVESW(2))
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
    END-DIVIDE
    DISPLAY "VALID"
    COMPUTE A B(GIVESW(2)) = 100 / 4
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
    END-COMPUTE
    DISPLAY "STORED " TOTALS " " TABLE-B(4:3)
    STOP RUN.
END PROGRAM PB8291W.
