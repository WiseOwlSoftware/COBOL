      *>--- conformance-case
      *> id: blank-when-zero-in-a-computational-group
      *> rules: [2002-SR-13.16.8.2-2, 2014-SR-13.18.8.2-2,
      *>    SR-13.18.8.3-2, 1985-SR-VI.5.4.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-blank-when-zero-clause-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.8.3 SR2: "The subject of the entry shall be
      *> implicitly or explicitly described as usage display or usage
      *> national." §1985:VI.5.4.3 SR2: the entry "must be described,
      *> either implicitly or explicitly, as USAGE IS DISPLAY." H1 has
      *> no USAGE clause and is computational by that of its group H;
      *> in the control the group says DISPLAY.
      *> Fails if only the USAGE clause of the entry itself is looked
      *> at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RBZ09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 G1 PIC 9(3).
       01  X PIC 9(3) BLANK WHEN ZERO.
       01  U PIC 9(3) USAGE DISPLAY BLANK WHEN ZERO.
       01  H USAGE COMPUTATIONAL.
<<         05 H1 PIC 9(3) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
