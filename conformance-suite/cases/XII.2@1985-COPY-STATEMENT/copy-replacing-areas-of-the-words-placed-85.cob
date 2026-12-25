      *>--- conformance-case
      *> id: copy-replacing-areas-of-the-words-placed-85
      *> rules: [1985-GR-XII.2.4-9]
      *> accept: [85]
      *> files: [CPYAREAA.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR9: "Each identifier-2, literal-2, and word-2
      *> that is to be placed into the resultant program begins in the
      *> same area of the resultant program as the leftmost library text
      *> word that participated in the match would appear if it had not
      *> been replaced."
      *> §1985:XII.2.4 GR9: "if a text word copied from the library
      *> begins in area A but follows another text word, which also
      *> begins in area A of the same line, and if replacement of a
      *> preceding text word in the line by replacement text of greater
      *> length occurs, the following text word begins in area B if it
      *> cannot begin in area A"
      *> The paragraph-name OLD-P begins in area A of the library text.
      *> The word-2 NEW-PARAGRAPH, written in area B of the COPY
      *> statement, begins in area A in its place, so it heads a
      *> paragraph.
      *> The library line P. Q. holds two words that begin in area A
      *> (columns 8 and 11). The pseudo-text LONGER-PARAGRAPH. PERFORM,
      *> longer than P., pushes Q out of area A, so it begins in area B
      *> and is the operand of PERFORM: the paragraph LONGER-PARAGRAPH
      *> performs Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYAREAS.
       PROCEDURE DIVISION.
       M-P.
           PERFORM NEW-PARAGRAPH.
           PERFORM LONGER-PARAGRAPH.
           STOP RUN.
       Q.
           DISPLAY "IN Q".
           COPY CPYAREAA REPLACING OLD-P BY NEW-PARAGRAPH
                                   ==P.== BY
       ==LONGER-PARAGRAPH. PERFORM==.
       LAST-P.
           DISPLAY "NEVER".
