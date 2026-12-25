      *>--- conformance-case
      *> id: pb466-paragraph-name-duplicated-in-section-control
      *> rules: [SR-8.4.2.2.3-7, 2014-SR-8.4.1.1.2-7,
      *>    2002-SR-8.4.1.1.2-5, 1985-SR-IV.4.3.8.1-L2.6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb466-paragraph-name-duplicated-in-section:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB466SR7-C.
       PROCEDURE DIVISION.
       S-ONE SECTION.
       P-REF.
           DISPLAY "START".
           GO TO DUP-P.
       DUP-P.
           DISPLAY "FIRST".
           STOP RUN.
        DUP-Q.
           DISPLAY "SECOND".
           STOP RUN.
