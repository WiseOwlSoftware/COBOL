*>--- conformance-case
*> id: suite14_middle_dot_in_a_word
*> rules: [2014-GR-B.3.2-p1, 2002-GR-C.2.2-p1]
*> accept: [2002, 2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:B.3.2: the hyphen-minus, the underscore and the middle dot, 00B7, are permitted in a user-defined word beside the characters
*> of TR 10176. §2002:C.2.2 lists the same three characters. The data-name COL·LECCIO holds the middle dot between two letters, which is the place Catalan gives it.
*> The last name, without the dot, is another word, so the two items keep two values. The program applies to an implementation
*> that has extended letters and this character in its compile-time coded character set (§2014:8.1.2.1 GR4a).
*> Fails if the middle dot is refused in a word, ends the word or is left out of it.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24MIDOT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 COL·LECCIO PIC X(4) VALUE "WITH".
01 COLLECCIO PIC X(7) VALUE "WITHOUT".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY COL·LECCIO
    DISPLAY col·leccio
    DISPLAY COLLECCIO
    STOP RUN.
