*>--- conformance-case
*> id: scr-show-accept-two-currency-strings
*> rules: [2002-GR-14.8.1.3-22, 2014-GR-14.9.1.3-22, GR-14.9.1.4-22, 2002-GR-12.2.6.3-13, 2014-GR-12.3.6.3-13,
*>    GR-12.3.7.4-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-accept-two-currency-strings.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.3 GR13: "The CURRENCY SIGN clause is used to specify a currency string that is placed into
*> numeric-edited data items when they are used as receiving items and de-edited from the data item when it is used as
*> a sending item that has a numeric or numeric-edited receiving item." The SPECIAL-NAMES paragraph may hold more
*> than one CURRENCY SIGN clause, each with its currency symbol (§2002:12.2.6.1), and a PICTURE uses one of them.
*> §2002:14.8.1.3 GR22 b: "If the screen item is numeric-edited, the data is transferred as though the following
*> statement were executed: COMPUTE receiving-field = FUNCTION NUMVAL-C (screen-item)".
*> The program has the currency strings EUR, with the symbol F, and $. Its screen record has a numeric-edited item
*> for each, and the operator keys EUR00,005.25 in the first and $00,007.00 in the second, then the enter key. Each
*> field holds its number beside the currency string of its own PICTURE, the string the item itself shows, so the
*> transfers give 5.25 and 7.00, the completion is successful and NOT ON EXCEPTION is executed.
*> The rule that a NUMVAL-C written without argument-2 needs "only one currency string for the compilation unit"
*> (§2002:15.55.2 AR4) is a rule of a function-identifier a program writes; this program writes none. Which currency
*> string the transfer looks for when the compilation unit has two is not in the text: the string of the item's own
*> PICTURE is the reading under which the item accepts what it shows.
*> A compiler that refuses the program for its two CURRENCY SIGN clauses, or that reads both fields with one
*> currency string and leaves the other field as inconsistent data, fails. The standard input holds the keys of the
*> operator; a line end is the enter key. The record is AUTO, so the cursor goes to the second field when the first
*> is full, and each field is filled whole, so the keys give the same content whether a key replaces a character or
*> is inserted.
*> The later texts have the same rules: §2014:12.3.6.3 GR13 and §2014:14.9.1.3 GR22, §2023:12.3.7.4 GR13 and
*> §2023:14.9.1.4 GR22.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWACCUR.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "F"
    CURRENCY SIGN IS "$".
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-F PIC 9(5)V99 VALUE 1234.5.
01  WS-D PIC 9(5)V99 VALUE 22.75.
01  WS-FE PIC 9(5).99.
01  WS-DE PIC 9(5).99.
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1 AUTO.
    05  LINE 1 COLUMN 1 PIC F99,999.99 USING WS-F.
    05  LINE 2 COLUMN 1 PIC $99,999.99 USING WS-D.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    MOVE WS-F TO WS-FE
    MOVE WS-D TO WS-DE
    MOVE SPACES TO RESULT-LINE
    STRING "TWO CURRENCY STRINGS " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THE FIELD OF EUR=" WS-FE DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THE FIELD OF $=" WS-DE DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
