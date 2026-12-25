      *>--- conformance-case
      *> id: same-name-twice-in-one-program-85
      *> rules: [1985-SR-X.1.3.8.1-p1, 1985-SR-X.3.1.3-2]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "two contained programs have the name TWICEX"}
      *> control: same-name-twice-in-one-program-85-control
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.8.1: "when two programs in a run unit are
      *> identically named, at least one of those two programs must be
      *> directly or indirectly contained within another separately
      *> compiled program which does not contain the other of those two
      *> programs."
      *> The two programs TWICEX are in different programs, TWICEA and
      *> TWICEB, but in the one separately compiled program TWICEO,
      *> which contains both of them.
      *> Fails if it is enough that they are contained in different
      *> programs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWICEO.
       PROCEDURE DIVISION.
       P1.
           CALL "TWICEA".
           CALL "TWICEB".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWICEA.
       PROCEDURE DIVISION.
       P2.
           CALL "TWICEX".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. TWICEX.
       PROCEDURE DIVISION.
       P3.
           DISPLAY "X OF A".
           EXIT PROGRAM.
       END PROGRAM TWICEX.
       END PROGRAM TWICEA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWICEB.
       PROCEDURE DIVISION.
       P4.
           CALL "TWICEX".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. TWICEX.
       PROCEDURE DIVISION.
       P5.
           DISPLAY "X OF B".
           EXIT PROGRAM.
       END PROGRAM TWICEX.
       END PROGRAM TWICEB.
       END PROGRAM TWICEO.
