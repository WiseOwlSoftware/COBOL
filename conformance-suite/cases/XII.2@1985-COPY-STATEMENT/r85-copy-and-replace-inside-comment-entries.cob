      *>--- conformance-case
      *> id: r85-copy-and-replace-inside-comment-entries
      *> rules: [1985-SR-XII.2.3-10, 1985-SR-XII.3.3-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR10: "If the word COPY appears in a comment-entry
      *> or in the place where a comment-entry may appear, it is
      *> considered part of the comment-entry." §1985:XII.3.3 SR8 says
      *> the same of the word REPLACE.
      *> The words stand in the middle of the text of two
      *> comment-entries, each in the form of a whole statement, and
      *> each begins the second line of its comment-entry, in area B:
      *> a comment-entry "may be contained on one or more lines"
      *> (§1985:VI.3.2.1.2 SR1). A compiler that ends the comment-entry
      *> with the line of its paragraph header processes these. The
      *> library text R7ENONE is absent, and the DISPLAY statement keeps
      *> its literal. Fails if the library text is asked for or if the
      *> literal is replaced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ECIC.
       AUTHOR. THE TEAM. SEE COPY R7ENONE. FOR THE NAMES.
           COPY R7ENONE.
       SECURITY. NONE, REPLACE =="KEPT"== BY =="CHANGED"==. IS TEXT.
           REPLACE =="KEPT"== BY =="LOST"==.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "KEPT".
           STOP RUN.
