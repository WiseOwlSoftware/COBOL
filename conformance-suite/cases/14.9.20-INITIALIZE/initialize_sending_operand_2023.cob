*>--- conformance-case
*> id: initialize_sending_operand_2023
*> rules: [SR-14.9.20.3-8]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.20.3 SR8: "If the REPLACING phrase is specified, literal-1 or the data item referenced by identifier-2 is the
*> sending operand. If the REPLACING phrase is not specified, the sending operand is determined according to the following general
*> rules."
*> LITERAL: A and N take the literals of their categories. ITEM: A and N take the content of WX and WN at the time of the
*> statement. NONE: without the phrase A takes spaces and N zero (§2023:14.9.20.4 GR6c).
*> Fails if an item keeps its content, or takes spaces, zero or its VALUE where REPLACING gives another sender.
IDENTIFICATION DIVISION.
PROGRAM-ID. INITSEND23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 A PIC X(4) VALUE "VALU".
   05 N PIC 9(3) VALUE 777.
01 WX PIC X(2) VALUE "??".
01 WN PIC 9(3) VALUE 0.
01 NE PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    INITIALIZE G REPLACING ALPHANUMERIC DATA BY "LIT" NUMERIC DATA BY 42
    MOVE N TO NE
    DISPLAY "LITERAL [" A "] " NE
    MOVE "IT" TO WX MOVE 815 TO WN
    INITIALIZE G REPLACING ALPHANUMERIC DATA BY WX NUMERIC DATA BY WN
    MOVE N TO NE
    DISPLAY "ITEM [" A "] " NE
    INITIALIZE G
    MOVE N TO NE
    DISPLAY "NONE [" A "] " NE
    STOP RUN.
