      *>--- conformance-case
      *> id: suite14_same_as_sign_of_group
      *> rules: [GR-13.18.49.4-5, 2014-GR-13.18.49.3-5,
      *>    2002-GR-13.16.47.3-5, SR-13.18.49.3-9, 2014-SR-13.18.49.2-9,
      *>    2002-SR-13.16.47.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.49.3 GR5: "If an alphanumeric group item, national
      *> group item, or strongly-typed group item to which data-name-1
      *> is subordinate contains a SIGN clause, the effect is as though
      *> that SIGN clause had been specified for the subject of the
      *> entry."
      *> S1 and S2 have no SIGN clause of their own; the group above
      *> each one has it. Y1 and Y2 get it from there: a separate
      *> leading and a separate trailing sign, so each takes four
      *> character positions and shows its sign as a character.
      *> §2014:13.18.49.2 SR9: "A group item to which the subject of
      *> the entry is subordinate shall not contain a GROUP-USAGE,
      *> SIGN, or USAGE clause." The legal side: W and its group V have
      *> none of the three.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SASGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 SIGN IS LEADING SEPARATE CHARACTER.
           05  S1 PIC S9(3).
       01  G2 SIGN IS TRAILING SEPARATE CHARACTER.
           05  H2.
               10  S2 PIC S9(3).
       01  W.
           05  V.
               10  Y1 SAME AS S1.
               10  Y2 SAME AS S2.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -12 TO Y1
           MOVE -34 TO Y2
           IF W = "-012034-"
               DISPLAY "NEGATIVE OK"
           ELSE
               DISPLAY "NEGATIVE ?"
           END-IF
           MOVE 345 TO Y1
           MOVE 6 TO Y2
           IF W = "+345006+"
               DISPLAY "POSITIVE OK"
           ELSE
               DISPLAY "POSITIVE ?"
           END-IF
           STOP RUN.
