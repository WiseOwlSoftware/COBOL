*>--- conformance-case
*> id: extended_letters_equal_their_national_letters
*> rules: [GR-8.1.3.2-3, 2014-GR-8.1.2.1-3]
*> accept: {from: 2014}
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2023:8.1.3.2 GR3 b) (§2014:8.1.2.1 GR3 b)): "Each basic letter, basic
*> digit, basic special character, and extended letter represented in the
*> alphanumeric character set is equivalent to its corresponding basic
*> letter, basic digit, basic special character, and extended letter,
*> represented in the national character set, respectively."
*> é and Ä are extended letters. The two alphanumeric ones equal the two
*> national ones as items, as a literal, and after a MOVE to a national item.
*> é is another letter than the basic letter e.
*> Fails if an extended letter becomes a substitute character or two
*> characters on its way to the national set.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BEXTN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(2) VALUE "éÄ".
01 N PIC N(2) VALUE N"éÄ".
01 M PIC N(2).
01 X1 PIC X VALUE "é".
01 N1 PIC N VALUE N"e".
PROCEDURE DIVISION.
MAIN-P.
    IF X = N DISPLAY "ITEMS EQUAL" ELSE DISPLAY "ITEMS NOT EQUAL" END-IF
    IF N = "éÄ" DISPLAY "LITERAL EQUAL" ELSE DISPLAY "LITERAL NOT EQUAL" END-IF
    MOVE X TO M
    IF M = N DISPLAY "MOVED EQUAL" ELSE DISPLAY "MOVED NOT EQUAL" END-IF
    IF X1 = N1 DISPLAY "BASIC LETTER EQUAL" ELSE DISPLAY "BASIC LETTER NOT EQUAL" END-IF
    STOP RUN.
