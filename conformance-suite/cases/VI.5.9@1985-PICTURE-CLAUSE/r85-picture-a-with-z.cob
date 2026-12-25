      *>--- conformance-case
      *> id: r85-picture-a-with-z
      *> rules: [1985-SR-VI.5.9.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-picture-a-with-z-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.3 SR2: "A character-string consists of certain
      *> allowable combinations of characters in the COBOL character
      *> set used as symbols."
      *> No category has A together with Z (§1985:VI.5.9.4 GR2 to GR6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85AZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC AAZZ.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCD" TO W.
           DISPLAY "[" W "]".
           STOP RUN.
