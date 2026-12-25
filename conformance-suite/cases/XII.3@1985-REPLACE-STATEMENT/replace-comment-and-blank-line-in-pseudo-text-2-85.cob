      *>--- conformance-case
      *> id: replace-comment-and-blank-line-in-pseudo-text-2-85
      *> rules: [1985-GR-XII.3.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.4 GR7: "Comment lines or blank lines in
      *> pseudo-text-2 are placed into the resultant program unchanged".
      *> A comment line and a blank line stand between the two words of
      *> pseudo-text-2. They stay a comment line and a blank line, so
      *> the program displays SHOWN; a compiler that places the words of
      *> the comment line as text refuses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLCOMNT.
       PROCEDURE DIVISION.
           REPLACE ==XX== BY ==DISPLAY
      *    PSEUDO-TEXT COMMENT, NOT SOURCE TEXT

               "SHOWN"==.
       MAIN-P.
           XX.
           STOP RUN.
