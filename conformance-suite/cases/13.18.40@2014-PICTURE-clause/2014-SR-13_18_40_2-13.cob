      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-13
      *> rules: [2014-SR-13.18.40.2-13, SR-13.18.40.3-16,
      *>    2002-SR-13.16.38.2-12, 1985-GR-VI.5.9.4-8]
      *> flag: {kind: syntax, at: {from: 85}, why: "the violation
      *>    stands in the character-string"}
      *> control: 2014-SR-13_18_40_2-13-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR16: "The symbol 'P' may appear only as a
      *> continuous string of 'P's in the leftmost or rightmost digit
      *> positions in character-string-1" (§2014:13.18.40.2 SR13 and
      *> §2002:13.16.38.2 SR12 the same). The marked character-string
      *> has two strings of P, one at each end. A compiler that asks of
      *> each P only whether it stands at an end takes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R108.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC PP9PP.
       01  B PIC 9PP.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 500 TO B.
           IF B = 500
               DISPLAY "FIVE HUNDRED"
           END-IF.
           STOP RUN.
