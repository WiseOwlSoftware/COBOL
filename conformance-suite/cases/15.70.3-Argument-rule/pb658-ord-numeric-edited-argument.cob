*>--- conformance-case
*> id: pb658-ord-numeric-edited-argument
*> rules: [AR-15.70.3-1, 2014-AR-15.65.2-1, 2002-AR-15.57.2-1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: ord_of_a_one_position_alphanumeric_item
*> source-format: free
*>---
*> §2023:15.70.3 AR1 (§2014:15.65.2 AR1, §2002:15.57.2 AR1): "Argument-1
*> shall be one character position in length and shall be of category
*> alphabetic, alphanumeric, or national". The item with PIC Z is one
*> character position long and of class alphanumeric, but its category is
*> numeric-edited (§2023:8.5.2.1 Table 2), so a compiler that looks at the
*> class and the length alone takes it. The control has PIC X in its place.
*> The 1989 module asks for the class (§1989:A.2.31.3 AR1), so 85 accepts
*> the program (kb/Work PB658, PB5162).
IDENTIFICATION DIVISION.
PROGRAM-ID. ORDNE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE IS A15.
SPECIAL-NAMES.
    ALPHABET A15 IS "1" "5".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z VALUE "5".
01 R PIC 9.
01 X REDEFINES R PIC X.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R = FUNCTION ORD(ED)  *> <<
    DISPLAY "ORD " X
    STOP RUN.
