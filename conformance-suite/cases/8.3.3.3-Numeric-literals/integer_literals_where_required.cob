*>--- conformance-case
*> id: integer_literals_where_required
*> rules: [SR-8.3.3.3.2-p2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.3.3.3.2: "An integer literal is a fixed-point numeric literal that contains no decimal point." OCCURS, the
*> integer added to an index-name in a subscript, and PERFORM ... TIMES take an integer literal and no other numeric literal, and
*> so does the argument of CHAR, in STANDARD-1, whose character 66 is A; a subscript and a reference modifier take one too.
*> Leading zeros keep a literal an integer, and so does the separator period that ends a sentence after it, which is no decimal
*> point.
*> Derived: T holds 12345: D(3) is 3, T(2:3) is 234, D(1 + 3) is 4, D(0005) is 5; three times 1 is 3; 3 + 9 is 12.0 and 6 + 7 is 13.0.
*> Fails if a literal without a decimal point is not taken for an integer, or if a period after one becomes a part of it.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8INT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
SPECIAL-NAMES.
    ALPHABET ISO-SEQ IS STANDARD-1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T VALUE "12345".
   05 D PIC X OCCURS 5 INDEXED BY IX.
01 C PIC 99 VALUE 0.
01 E PIC Z9.
01 E1 PIC Z9.9.
PROCEDURE DIVISION.
MAIN-P.
    SET IX TO 1
    DISPLAY D(3) " " T(2:3) " " D(IX + 3) " " D(0005)
    PERFORM 3 TIMES
        ADD 1 TO C
    END-PERFORM
    MOVE C TO E
    DISPLAY E
    DISPLAY FUNCTION CHAR(66)
    ADD 9 TO C.
    MOVE C TO E1.
    DISPLAY E1.
    COMPUTE C = 6 + 7.
    MOVE C TO E1.
    DISPLAY E1.
    STOP RUN.
