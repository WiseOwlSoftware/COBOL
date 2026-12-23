*>--- conformance-case
*> id: substitute_pairs_one_pass
*> rules: [RV-15.87.4-3, RV-15.87.4-4]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
      *> §2023:15.87.4 RV3 copies argument-1 left to right and, after a substitution, "proceeds from the character position that is
      *> equal to the current character position of argument-1 plus the length of argument-2"; RV4: for each subsequent pair "the
      *> execution starts from the first character position following the previous substitution". So text that a substitution
      *> supplied is never matched again: x -> y and y -> x exchange the letters (one whole pass per pair would give "xx"),
      *> and "aaa" holds one "aa" taken from the left, leaving the third a.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBSWAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "xyyx".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION SUBSTITUTE ("xy" "x" "y" "y" "x")
           DISPLAY FUNCTION SUBSTITUTE (V "x" "yy" "y" "x")
           DISPLAY FUNCTION SUBSTITUTE ("aaa" "aa" "b")
           DISPLAY FUNCTION SUBSTITUTE ("aab" "a" "ab" "b" "c")
           STOP RUN.
