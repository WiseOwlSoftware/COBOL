*>--- conformance-case
*> id: figurative_in_national_context
*> rules: [GR-8.3.3.6.4-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.3.3.6.4 GR1: "When a figurative constant is used in a context requiring national characters, the figurative constant
*> represents a national character value." Anywhere else "the figurative constant represents an alphanumeric character value".
*> For both, ZERO, SPACE and QUOTE are the characters 0, space and the quotation mark.
*> Each is moved to and compared with a national and an alphanumeric item of three positions: the national item then holds the
*> national characters N"0", N" " and N"""", which the literals show, and the alphanumeric one 0, space and ". In a VALUE clause
*> and in INSPECT the same: N"A0B" has one ZERO.
*> Fails if a national item gets the codes of alphanumeric characters, or the other way around, or if a constant is another
*> character.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8FNC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC N(3).
01 X PIC X(3).
01 NQ PIC N(3) VALUE QUOTES.
01 XQ PIC X(3) VALUE QUOTES.
01 NI PIC N(3) VALUE N"A0B".
01 C PIC 9 VALUE 0.
01 CE PIC 9.9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE ZEROS TO N X
    DISPLAY "[" X "]"
    IF N = N"000" AND N = ZERO AND X = ZERO DISPLAY "ZERO" ELSE DISPLAY "ZERO WRONG" END-IF
    MOVE SPACES TO N X
    DISPLAY "[" X "]"
    IF N = N"   " AND N(1:1) = N" " AND N = SPACE AND X = SPACE AND N NOT = ZERO DISPLAY "SPACE" ELSE DISPLAY "SPACE WRONG" END-IF
    MOVE QUOTES TO N X
    DISPLAY "[" X "]"
    IF N = N'"""' AND N = QUOTE AND X = QUOTE AND N NOT = SPACE DISPLAY "QUOTE" ELSE DISPLAY "QUOTE WRONG" END-IF
    IF NQ = N AND XQ = X DISPLAY "VALUE" ELSE DISPLAY "VALUE WRONG" END-IF
    INSPECT NI TALLYING C FOR ALL ZERO
    MOVE C TO CE
    DISPLAY "TALLY " CE
    STOP RUN.
