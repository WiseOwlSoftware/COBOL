      *>--- conformance-case
      *> id: r85-alter-go-to-depending
      *> rules: [1985-SR-VI.6.7.3-1, 1985-SR-VI.6.15.3-2]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the ALTER statement and the paragraph it names"}
      *> control: r85-alter-go-to-depending-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.7.3 SR1: "Procedure-name-1 is the name of a
      *> paragraph that contains a single sentence consisting of a GO
      *> TO statement without the DEPENDING phrase."
      *> The GO TO statement of P1 has the DEPENDING phrase.
      *> §1985:VI.6.15.3 SR2: "When a paragraph is referenced by an
      *> ALTER statement, that paragraph can consist only of a
      *> paragraph header followed by a format 1 GO TO statement." P1
      *> is one GO TO statement, but of format 2. Fails if a compiler
      *> asks only for one GO TO statement in the paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ALGD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
<<         ALTER P1 TO PROCEED TO P3.
       P1.
<<         GO TO P2 P3 DEPENDING ON N.
       P2.
           DISPLAY "P2".
           STOP RUN.
       P3.
           DISPLAY "P3".
           STOP RUN.
