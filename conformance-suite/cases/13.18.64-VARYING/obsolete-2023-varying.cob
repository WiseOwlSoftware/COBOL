      *>--- conformance-case
      *> id: obsolete-2023-varying
      *> rules: [GR-13.18.64.1-p2]
      *> accept: {from: 2023}
      *> flag: {kind: obsolete, at: {from: 2023}}
      *> control: obsolete-2023-varying-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.1 p2: "The VARYING clause feature of the
      *> VALIDATE facility is an obsolete feature."
      *> §2023:4.2.13: a warning mechanism is "to indicate use of an
      *> obsolete element". The program is legal, runs, and has the
      *> element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9 VALUE 1.
<<         05  M PIC 9 OCCURS 2 VARYING K FROM 1 BY 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
