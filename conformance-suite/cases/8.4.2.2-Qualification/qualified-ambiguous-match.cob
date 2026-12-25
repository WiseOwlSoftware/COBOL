      *>--- conformance-case
      *> id: qualified-ambiguous-match
      *> rules: [SR-8.4.2.2.1-p1, SR-8.4.2.2.3-4, SR-8.4.2.2.3-1,
      *>    2014-SR-8.4.1.1.2-1, 2002-SR-8.4.1.1.2-1,
      *>    1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.3.8.1-3,
      *>    2002-SR-8.4.1.1-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: qualified-ambiguous-match-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.3 SR1 (§2014:8.4.1.1.2 SR1, §2002:8.4.1.1.2
      *> SR1): uniqueness is established "through a sequence of
      *> qualifiers that precludes any ambiguity of reference".
      *> §1985:IV.4.3.8.1 has the same rule. Two X hold a Y each, so
      *> the qualifier X leaves two items.
      *> A compiler that is content with one qualifier and takes the
      *> first Y IN X fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R31NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           02  X.
               03  Y PIC X VALUE "A".
       01  G2.
           02  X.
               03  Y PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY Y IN X.
           STOP RUN.
