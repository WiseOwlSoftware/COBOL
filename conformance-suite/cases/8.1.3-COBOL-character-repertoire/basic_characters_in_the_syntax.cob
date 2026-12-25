*>--- conformance-case
*> id: basic_characters_in_the_syntax
*> rules: [GR-8.1.1-p3, GR-8.1.2-p7, GR-8.1.3.2-1, GR-8.8.1.2-2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.1.1 p3: "The COBOL character repertoire is a repertoire of characters used in defining the syntax of the language."
*> §2023:8.1.2 p7 sends the source code rules to 8.1.3, and §2023:8.1.3.2 GR1 has the implementor map "each basic letter, basic
*> digit, basic special character" to a coded character set, whichever it is. So each of them has its part in the syntax of this
*> program: the 26 letters, written large where a name is declared and small where it is used; the 10 digits in a name and in a
*> numeric literal; and + - * / = $ , ; . " ' ( ) > < & : _ and the space, each in the role the language gives it.
*> Derived: 1234567890 + 1 is 1234567891; (2 + 3) * 4 - 6 / 2 is 17, edited by $9,999.99 to $0,017.00; "AB" & 'CD' is ABCD
*> and its characters 2 to 3 are BC.
*> Fails if a character is not mapped, or is mapped to another one of the repertoire: the program is refused, or a line differs.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8REP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ABCDEFGHIJKLMNOPQRSTUVWXYZ PIC X(7) VALUE "LETTERS".
01 N0123456789 PIC 9(10) VALUE 1234567890.
01 UNDER_SCORE PIC X(4) VALUE "LINE".
01 R PIC 9(4).
01 AMOUNT PIC $9,999.99.
01 DIGITS-E PIC 9(9)B9.
01 JOINED PIC X(4) VALUE "AB" & 'CD'.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY abcdefghijklmnopqrstuvwxyz
    ADD +1 TO n0123456789
    MOVE n0123456789 TO digits-e
    DISPLAY digits-e
    COMPUTE r = (2 + 3) * 4 - 6 / 2
    MOVE r TO amount
    DISPLAY amount
    IF r > 16 AND r < 18 AND r = 17 DISPLAY "RELATIONS" END-IF
    DISPLAY under_score
    DISPLAY joined(2:2)
    DISPLAY "X", 'Y'; "Z".
    STOP RUN.
