      *>--- conformance-case
      *> id: pb466-ambiguous-procedure-name-control
      *> rules: [SR-8.4.2.2.1-6, 2014-SR-8.4.1.1-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of the tests of an ambiguous paragraph-name: every
      *> reference is qualified by its section-name (§2023:8.4.2.2.2
      *> format 4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB466AMD.
       PROCEDURE DIVISION.
       S-REF SECTION.
       P-REF.
           DISPLAY "START".
           PERFORM DUP-A IN S-TWO.
           PERFORM UNIQ-A THRU DUP-B IN S-ONE.
           GO TO DUP-B IN S-TWO.
       S-ONE SECTION.
       DUP-A.
           DISPLAY "ONE-A".
       UNIQ-A.
           DISPLAY "ONE-UNIQ".
       DUP-B.
           DISPLAY "ONE-B".
       S-TWO SECTION.
       DUP-A.
           DISPLAY "TWO-A".
       DUP-B.
           DISPLAY "TWO-B".
           STOP RUN.
