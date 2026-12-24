      *>--- conformance-case
      *> id: inline-comment-without-a-space-before-it
      *> rules: [SR-6.2.3.2-2, 2014-SR-6.2.2.1-2, 2002-SR-6.1.2.1-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: floating_comment_indicators
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR2: "The floating comment indicator of an inline
      *> comment shall be preceded by a separator space". The one on the
      *> marked line follows the letter X.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTCMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE "ABC" TO X*> COMMENT
           MOVE "DEF" TO X *> COMMENT
           DISPLAY X
           STOP RUN.
