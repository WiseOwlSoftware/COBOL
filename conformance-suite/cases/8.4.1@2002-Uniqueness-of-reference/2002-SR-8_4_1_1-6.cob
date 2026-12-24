      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-6
      *> rules: [2002-SR-8.4.1.1-6, 2014-SR-8.4.1-p1, 2002-SR-8.4.1-p1,
      *>    SR-8.4.2.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_4_1_1-6-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.1 p1, §2014:8.4.1 p1, §2023:8.4.2.1 p1: "In order
      *> to use a resource, a statement shall contain a reference
      *> that uniquely identifies that resource."
      *> Two groups have an item FLD each, and the marked statement
      *> names FLD without a qualifier, so the reference identifies
      *> neither.
      *> Fails if a compiler takes one of the two items, the first or
      *> the last one described.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
           05 FLD PIC X(3) VALUE "AAA".
       01 GRP-B.
           05 FLD PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY FLD.
           STOP RUN.
