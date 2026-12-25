      *>--- conformance-case
      *> id: w73a-hex-literal-non-hex-digit
      *> rules: [SR-8.3.3.2.3-5, SR-8.3.3.1-p3, 2014-SR-8.3.1.2.1.2-5,
      *>    2014-SR-8.3.1.2-p3, 2014-FMT-8.3.1.2.1.1, 2014-SR-8.1.2-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: w73a-hex-literal-non-hex-digit-control
      *>---
      *> kb/Work PB1394 - ISO 8.3.3.2.3 SR5: "Hex-character-sequence-1
      *>  shall be composed of hexadecimal digits". 8.3.5 rule 5 makes
      *>  X" an opening delimiter, so X"GG" can only be a malformed
      *>  hexadecimal literal. Before the fix the lexer's hex body
      *>  refused G, the literal re-lexed as the data-name X followed by
      *>  the literal "GG", and beside the item X below the program
      *>  compiled and printed ZZZGG. COBOL2630 at every edition with
      *>  the hexadecimal format (2002+).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGW73AHX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ZZZ".
       PROCEDURE DIVISION.
<<         DISPLAY X"GG".
           STOP RUN.
