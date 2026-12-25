*>--- conformance-case
*> id: basic_letters_a_to_z_are_one_in_both_cases
*> rules: [2002-GR-D.2.1-1]
*> accept: [2002]
*> source-format: free
*>---
*> §2002:D.2.1 rule 1: the pairs of the basic letters, 0041 and 0061 to 005A
*> and 007A. Each name holds the 26 letters; it is declared in one case and
*> used in the other. A compiler that leaves one of the pairs out does not find
*> the name.
IDENTIFICATION DIVISION.
PROGRAM-ID. AZFOLD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ABCDEFGHIJKLMNOPQRSTUVWXYZ PIC X(5) VALUE "UPPER".
01 zyxwvutsrqponmlkjihgfedcba PIC X(5) VALUE "SMALL".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY abcdefghijklmnopqrstuvwxyz
    DISPLAY ZYXWVUTSRQPONMLKJIHGFEDCBA
    STOP RUN.
