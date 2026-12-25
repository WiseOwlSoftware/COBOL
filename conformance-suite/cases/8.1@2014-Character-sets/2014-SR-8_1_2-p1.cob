      *>--- conformance-case
      *> id: 2014-SR-8_1_2-p1
      *> rules: [SR-8.1.3.1-p1, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: picture_symbol_of_the_repertoire
      *> source-format: fixed
      *>---
      *> §2023:8.1.3.1 p1, §2014:8.1.2 p1, §2002:8.1.2 p1: "COBOL
      *> words, separators, picture symbols, numeric literals, ... are
      *> defined in the COBOL character repertoire."
      *> A picture symbol is a character of the COBOL character
      *> repertoire. The fullwidth letter X (U+FF38) is not in it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 A PIC Ｘ.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
