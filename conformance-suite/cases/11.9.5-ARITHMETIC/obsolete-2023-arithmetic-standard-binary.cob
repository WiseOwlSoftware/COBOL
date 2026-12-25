      *>--- conformance-case
      *> id: obsolete-2023-arithmetic-standard-binary
      *> rules: [GR-11.9.5.2-2, GR-11.9.11.2-2, GR-8.8.1.4.1-p1,
      *>    GR-8.8.1.4.2-p1, DOC-A.3-2]
      *> accept: {from: 2023}
      *> flag: {kind: obsolete, at: {from: 2023}}
      *> control: obsolete-2023-arithmetic-standard-binary-control
      *> requires: [A.3-2]
      *> source-format: fixed
      *>---
      *> §2023:11.9.5.2 GR2: "The STANDARD-BINARY mode of arithmetic is
      *> an obsolete feature"; §2023:11.9.11.2 GR2, §2023:8.8.1.4.1 p1,
      *> §2023:8.8.1.4.2 p1 (its intermediate data item) and §2023:A.3
      *> item 2 say the same. The clause is what asks for the mode.
      *> §2023:4.2.13: a warning mechanism is "to indicate use of an
      *> obsolete element". The program is legal, runs, and has the
      *> element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       OPTIONS.
<<         ARITHMETIC IS STANDARD-BINARY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
