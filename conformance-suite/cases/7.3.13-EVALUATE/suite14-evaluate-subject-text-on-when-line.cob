      *>--- conformance-case
      *> id: suite14-evaluate-subject-text-on-when-line
      *> rules: [SR-7.3.13.3-4, 2014-SR-7.3.10.2-4, 2002-SR-7.2.10.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_evaluate_subject_text_on_new_line
      *> source-format: fixed
      *>---
      *> §2014:7.3.10.2 SR4: "Text-1 shall begin on a new line."
      *> The text of the selected WHEN phrase begins on the line of the
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1PPKQ1G.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 2
       >>EVALUATE V
<<     >>WHEN 2 DISPLAY "TWO"
       >>END-EVALUATE
           STOP RUN.
