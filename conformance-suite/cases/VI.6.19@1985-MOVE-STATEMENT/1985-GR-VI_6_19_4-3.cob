      *>--- conformance-case
      *> id: 1985-GR-VI_6_19_4-3
      *> rules: [1985-GR-VI.6.19.4-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: 1985-GR-VI_6_19_4-3-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.4 GR3a: "The figurative constant SPACE, an
      *> alphanumeric edited data item, or an alphabetic data item must
      *> not be moved to a numeric or numeric edited data item."
      *> SPACE is moved to a numeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9(3).
       PROCEDURE DIVISION.
       P1.
<<         MOVE SPACE TO N.
           DISPLAY G.
           STOP RUN.
