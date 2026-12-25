      *>--- conformance-case
      *> id: pb390-alter-unknown-destination
      *> rules: [1985-SR-VI.6.7.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb390-alter-unknown-destination-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.7.3 SR2: "Procedure-name-2 is the name of a
      *> paragraph or section in the Procedure Division."
      *> W is a data item, and no paragraph or section has that name.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that does not look up the destination of ALTER or
      *> takes any name of the program (kb/Work PB390).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB390ALTD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "W".
       PROCEDURE DIVISION.
       P0.
<<         ALTER P1 TO PROCEED TO W.
       P1.
           GO TO P2.
       P2.
           DISPLAY "P2".
           STOP RUN.
       P3.
           DISPLAY "P3".
           STOP RUN.
