      *>--- conformance-case
      *> id: replace-comment-lines-in-pseudo-text-1-85
      *> rules: [1985-GR-XII.3.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.4 GR7: "Comment lines or blank lines occurring in
      *> the source program text and in pseudo-text-1 are ignored for
      *> purposes of matching"
      *> Pseudo-text-1 holds a comment line and a blank line between
      *> DISPLAY and "OLD". The statement DISPLAY "OLD". of the program
      *> holds neither and matches, so NEW is shown. If the two lines
      *> took part in the comparison, nothing would match and OLD would
      *> be shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLCMTP.
       PROCEDURE DIVISION.
           REPLACE ==DISPLAY
      * A COMMENT LINE INSIDE PSEUDO-TEXT-1

               "OLD"== BY ==DISPLAY "NEW"==.
       M-P.
           DISPLAY "OLD".
           STOP RUN.
