*>--- conformance-case
*> id: pseudo_text_on_successive_free_form_lines
*> rules: [SR-6.4.2-p1, 2014-SR-6.4.1-p1, 2002-SR-6.3.1-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:6.4.2 p1: pseudo-text "consisting of more than one character-string may be continued by
*> writing some of the character-strings and separators that constitute it on successive lines".
*> Both operands of the REPLACE statement go over two or three lines.
*> A compiler that ends pseudo-text at the end of its line does not translate the program or
*> displays A alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. PSFREE.
PROCEDURE DIVISION.
MAIN-P.
    REPLACE ==SAY
        IT== BY ==DISPLAY
        "A"
        "B"==.
    SAY IT.
    REPLACE OFF.
    STOP RUN.
