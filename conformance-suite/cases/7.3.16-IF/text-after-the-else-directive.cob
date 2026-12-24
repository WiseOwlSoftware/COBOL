      *>--- conformance-case
      *> id: text-after-the-else-directive
      *> rules: [SR-7.3.16.3-4, 2014-SR-7.3.14.2-4, 2002-SR-7.2.13.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: if_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR4: "Text-2 shall begin on a new line." Here it
      *> follows the word ELSE.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>IF V = 1
           DISPLAY "A"
<<     >>ELSE DISPLAY "B"
       >>END-IF
           STOP RUN.
