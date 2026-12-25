      *>--- conformance-case
      *> id: floating-comment-indicator-on-two-lines
      *> rules: [SR-6.2.3.2-3, 2014-SR-6.2.2.1-3, 2002-SR-6.1.2.1-3,
      *>    SR-6.3.5-p6, 2014-SR-6.3.4-p7, 2002-SR-6.2.4-p7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: floating-comment-indicator-on-two-lines-control
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR3: "All the characters forming a
      *> multiple-character floating indicator shall be specified on the
      *> same line." The second character stands on the marked line.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTCMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO X *> COMMENT
           MOVE "DEF" TO X *
<<    -    > COMMENT
           DISPLAY X
           STOP RUN.
