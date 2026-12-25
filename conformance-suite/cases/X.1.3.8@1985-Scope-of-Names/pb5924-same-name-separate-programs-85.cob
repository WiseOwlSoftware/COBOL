      *>--- conformance-case
      *> id: pb5924-same-name-separate-programs-85
      *> rules: [1985-SR-X.1.3.8.1-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], conflict: "the two separately
      *>    compiled programs that are both named DUPP"}
      *> control: pb5924-same-name-separate-programs-85-control
      *>---
      *> §1985:X.1.3.8.1 p1: "when two programs in a run unit are
      *> identically named, at least one of those two programs must be
      *> directly or indirectly contained within another separately
      *> compiled program which does not contain the other of those two
      *> programs"
      *> Two separately compiled programs of one run unit are named
      *> DUPP; neither is contained in another program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUPMAIN.
       PROCEDURE DIVISION.
       P1.
           CALL "DUPP".
           STOP RUN.
       END PROGRAM DUPMAIN.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. DUPP.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "FIRST".
           EXIT PROGRAM.
       END PROGRAM DUPP.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. DUPP.
       PROCEDURE DIVISION.
       P3.
           DISPLAY "SECOND".
           EXIT PROGRAM.
       END PROGRAM DUPP.
