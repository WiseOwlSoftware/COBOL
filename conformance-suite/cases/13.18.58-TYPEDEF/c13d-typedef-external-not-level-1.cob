      *>--- conformance-case
      *> id: c13d-typedef-external-not-level-1
      *> rules: [SR-13.18.58.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13d-typedef-external-not-level-1-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.58.3 SR3: a type declaration with EXTERNAL shall
      *> be at level-number 1. The marked one is at level 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D462.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05 T TYPEDEF EXTERNAL PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
