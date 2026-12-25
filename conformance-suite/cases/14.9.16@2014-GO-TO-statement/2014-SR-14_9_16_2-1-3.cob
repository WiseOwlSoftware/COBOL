      *>--- conformance-case
      *> id: 2014-SR-14_9_16_2-1-3
      *> rules: [2002-SR-14.8.16.2-1, 2014-SR-14.9.16.2-1,
      *>    SR-14.9.17.3-1, 1985-SR-VI.6.15.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-14_9_16_2-1-3-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.16.2 SR1 (§2002:14.8.16.2 SR1, §2023:14.9.17.3 SR1):
      *> "Identifier-1 shall reference a numeric elementary data item
      *> that is an integer." (§1985:VI.6.15.3 SR1 with "must".) SEL is
      *> a group item, whose only item is such an integer. The control
      *> names that item. Fails if a group item is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1GR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SEL.
           02 SEL-D PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         GO TO P1 P2 DEPENDING ON SEL.
           DISPLAY "FELL".
           STOP RUN.
       P1.
           DISPLAY "P1".
           STOP RUN.
       P2.
           DISPLAY "P2".
           STOP RUN.
