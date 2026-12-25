      *>--- conformance-case
      *> id: copy-comment-lines-of-pseudo-text-2-and-library-85
      *> rules: [1985-GR-XII.2.4-6]
      *> accept: [85]
      *> files: [CPYCMT85.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR6: "Comment lines or blank lines appearing in
      *> pseudo-text-2 are copied into the resultant program unchanged",
      *> and "Comment lines or blank lines appearing in library text are
      *> copied into the resultant source program unchanged" but for
      *> those within a match.
      *> Pseudo-text-2 is two literals with a comment line and a blank
      *> line between them, and the library text begins with a comment
      *> line and a blank line that stand in no match. They stay what
      *> they are, so the program displays NEW. A compiler that places
      *> the words of either comment line as source text refuses the
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYCOMNT.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPYCMT85 REPLACING ==XX== BY =="NE"
      *    PSEUDO-TEXT COMMENT, NOT SOURCE TEXT

               "W"==.
           STOP RUN.
