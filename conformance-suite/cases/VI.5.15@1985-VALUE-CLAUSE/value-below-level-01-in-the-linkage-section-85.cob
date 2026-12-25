      *>--- conformance-case
      *> id: value-below-level-01-in-the-linkage-section-85
      *> rules: [1985-GR-VI.5.15.6-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: value-only-in-condition-names-of-file-and-linkage-85
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.6 GR1b: "In the Linkage Section, the VALUE clause
      *> may be used only in condition-name entries." The marked entry
      *> is an item of level 05, the second of its record.
      *> Fails if the compiler refuses the VALUE clause of the level 01
      *> entry only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006LL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m1006f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  R1 PIC X.
           05  R2 PIC X.
               88  R2-B VALUE "B".
       LINKAGE SECTION.
       01  L.
           05  L1 PIC X.
<<         05  L2 PIC X VALUE "B".
               88  L2-B VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
