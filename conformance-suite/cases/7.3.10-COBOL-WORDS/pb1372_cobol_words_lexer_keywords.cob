*>--- conformance-case
*> id: pb1372_cobol_words_lexer_keywords
*> rules: [GR-7.3.10.4-2, GR-7.3.10.4-3]
*> accept: {from: 2023}
*> source-format: free
*>---
      *> PB1372 - ISO 1989:2023 7.3.10.4 GR2 and GR3: a synonym of PIC and a synonym of FUNCTION
      *> work wherever the keyword is required, and an UNDEFINEd PICTURE is a data-name.
      *> Fails if a synonym is no word of the syntax, or the undefined
      *> word is still reserved: the program is refused.
       >>COBOL-WORDS EQUATE "PIC" WITH "PX"
       >>COBOL-WORDS EQUATE "FUNCTION" WITH "FN"
       >>COBOL-WORDS UNDEFINE "PICTURE"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1372A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PX 9(3) VALUE 7.
       01 PICTURE PIC X(3) VALUE "PPP".
       01 Y PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       MAIN.
           IF X = 7
               DISPLAY "PX DESCRIBES X"
           END-IF.
           MOVE "QQQ" TO PICTURE.
           IF PICTURE = "QQQ"
               DISPLAY "PICTURE IS A DATA-NAME"
           END-IF.
           IF FN UPPER-CASE(Y) = "ABC"
               DISPLAY "FN BEGINS A FUNCTION"
           END-IF.
           STOP RUN.
