      *>--- conformance-case
      *> id: sign-of-a-group-with-an-unsigned-comp-item-85
      *> rules: [1985-SR-VI.5.12.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.12.3 SR2: "The numeric data description entries to
      *> which the SIGN clause applies must be described, implicitly or
      *> explicitly, as USAGE IS DISPLAY." §1985:VI.5.12.4 GR1: "The
      *> SIGN clause applies only to numeric data description entries
      *> whose PICTURE contains the character 'S'". B has no S, so the
      *> clause of the group does not apply to it and B may be
      *> COMPUTATIONAL. A has the separate leading sign: its three
      *> characters are -05.
      *> Fails if the compiler refuses every item of another usage in a
      *> group with a SIGN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006SG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G SIGN IS LEADING SEPARATE.
           05  A PIC S9(2).
           05  AX REDEFINES A PIC X(3).
           05  B PIC 9(4) COMP.
       01  B-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -5 TO A.
           MOVE 12 TO B.
           MOVE B TO B-E.
           DISPLAY "[" AX "][" B-E "]".
           STOP RUN.
