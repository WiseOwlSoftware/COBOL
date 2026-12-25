      *>--- conformance-case
      *> id: pseudo-text-delimiter-on-two-lines
      *> rules: [SR-6.3.5-p6, 2014-SR-7.2.1.3-p2, 2014-SR-6.3.4-p7,
      *>    2002-SR-6.2.4-p7, SR-7.2.2.4-p2, 2002-SR-7.1.1.3-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pseudo-text-delimiter-on-two-lines-control
      *> source-format: fixed
      *>---
      *> §2023:6.3.5: "All characters composing any multiple-character
      *> separator or multiple-character indicator shall be specified on
      *> the same line." The second character of the opening delimiter
      *> stands on the marked line.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSEUDO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       REPLACE =
<<    -    =XX1== BY ==ABC==.
       01 XX1 PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY ABC.
           STOP RUN.
