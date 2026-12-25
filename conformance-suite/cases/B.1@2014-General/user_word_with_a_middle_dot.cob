*>--- conformance-case
*> id: user_word_with_a_middle_dot
*> rules: [2014-SR-B.1-p2]
*> accept: [2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:B.1 paragraph 2: a user-defined word may hold the Middle Dot (00B7),
*> the hyphen-minus and the underscore. The three names differ in that
*> character alone, so each is a name of its own. A compiler that takes the
*> Middle Dot to be a separator, or does not know it, refuses the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. MIDDOT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 COL·LECCIÓ PIC X(2) VALUE "OK".
01 COL-LECCIÓ PIC X(6) VALUE "HYPHEN".
01 COL_LECCIÓ PIC X(10) VALUE "UNDERSCORE".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY COL·LECCIÓ
    DISPLAY col·lecció
    DISPLAY COL-LECCIÓ
    DISPLAY COL_LECCIÓ
    STOP RUN.
