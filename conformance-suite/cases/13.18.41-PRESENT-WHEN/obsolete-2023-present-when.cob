      *>--- conformance-case
      *> id: obsolete-2023-present-when
      *> rules: [GR-13.18.41.1-2, FMT-13.16.2]
      *> accept: {from: 2023}
      *> flag: {kind: obsolete, at: {from: 2023}}
      *> control: obsolete-2023-present-when-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.41.1 GR2: "The PRESENT WHEN clause feature of the
      *> VALIDATE facility is an obsolete feature"; §2023:13.16.2: "The
      *> validation format of the data description is an obsolete
      *> feature."
      *> §2023:4.2.13: a warning mechanism is "to indicate use of an
      *> obsolete element". The program is legal, runs, and has the
      *> element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9 VALUE 1.
<<         05  M PIC 9 PRESENT WHEN N = 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
