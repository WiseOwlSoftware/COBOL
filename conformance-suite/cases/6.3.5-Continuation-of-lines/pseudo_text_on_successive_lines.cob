      *>--- conformance-case
      *> id: pseudo_text_on_successive_lines
      *> rules: [SR-6.3.5-p1, 2014-SR-6.3.4-p1, 2002-SR-6.2.4-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.3.5 p1: pseudo-text "consisting of more than one
      *> character-string may be continued by starting subsequent COBOL
      *> words, literals, or picture character-strings in the
      *> program-text area of a subsequent line". Both operands of the
      *> REPLACE statement go over two or three lines and no
      *> character-string is broken.
      *> A compiler that ends pseudo-text at the end of its line does
      *> not translate the program or displays A alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSLINES.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==SAY
               IT== BY ==DISPLAY
               "A"
               "B"==.
           SAY IT.
           REPLACE OFF.
           STOP RUN.
