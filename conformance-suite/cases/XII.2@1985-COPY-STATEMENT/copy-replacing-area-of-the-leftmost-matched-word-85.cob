      *>--- conformance-case
      *> id: copy-replacing-area-of-the-leftmost-matched-word-85
      *> rules: [1985-GR-XII.2.4-9]
      *> accept: [85]
      *> files: [CPYAREAL.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR9: "Each identifier-2, literal-2, and word-2
      *> that is to be placed into the resultant program begins in the
      *> same area of the resultant program as the leftmost library text
      *> word that participated in the match would appear if it had not
      *> been replaced."
      *> The library text begins with OLD-P SECTION. and pseudo-text-1
      *> holds both words: OLD-P, the leftmost, begins in area A, and
      *> SECTION, the rightmost, in area B. NEW-P takes their place and
      *> begins in area A, so it heads a paragraph, which is performed.
      *> A compiler that puts NEW-P in the area of the last word of the
      *> match has no paragraph NEW-P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYAREAF.
       PROCEDURE DIVISION.
       M-P.
           PERFORM NEW-P.
           DISPLAY "BACK".
           STOP RUN.
           COPY CPYAREAL REPLACING ==OLD-P SECTION== BY NEW-P.
       LAST-P.
           DISPLAY "NEVER".
