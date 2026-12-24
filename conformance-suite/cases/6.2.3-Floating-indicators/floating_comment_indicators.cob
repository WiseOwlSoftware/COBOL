      *>--- conformance-case
      *> id: floating_comment_indicators
      *> rules: [SR-6.2.3.2-2, 2014-SR-6.2.2.1-2, SR-6.2.3.2-3,
      *>    2014-SR-6.2.2.1-3, 2002-SR-6.1.2.1-2, 2002-SR-6.1.2.1-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR2 and SR3: a space precedes each floating
      *> comment indicator, and its two characters stand on one line.
      *> The control of inline-comment-without-a-space-before-it,
      *> floating-comment-indicator-on-two-lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTCMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO X *> COMMENT
           MOVE "DEF" TO X *> COMMENT
           DISPLAY X
           STOP RUN.
