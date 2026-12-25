      *>--- conformance-case
      *> id: r85-picture-x-with-cr
      *> rules: [1985-SR-VI.5.9.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-picture-x-with-cr-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.3 SR2: "A character-string consists of certain
      *> allowable combinations of characters in the COBOL character
      *> set used as symbols."
      *> No category has X together with CR (§1985:VI.5.9.4 GR2 to
      *> GR6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85XCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC XXCR.
       PROCEDURE DIVISION.
       P1.
           MOVE "AB" TO W.
           DISPLAY "[" W "]".
           STOP RUN.
