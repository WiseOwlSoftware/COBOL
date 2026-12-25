      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-25-7
      *> rules: [2014-SR-13.18.40.2-25, SR-13.18.40.3-27,
      *>    2002-SR-13.16.38.2-24]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_40_2-25-7-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR27: "No more than one of the following may
      *> be specified in character-string-1", among them "a string of
      *> two or more symbols '+'" and "a string of one or more symbols
      *> '*'" (§2014:13.18.40.2 SR25 and §2002:13.16.38.2 SR24 the
      *> same). The marked character-string has both. A compiler that
      *> knows Z in that list and forgets the asterisk takes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3525.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC ++**9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
