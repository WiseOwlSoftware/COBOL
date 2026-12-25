      *>--- conformance-case
      *> id: e85-common-program-calls-its-own-name
      *> rules: [1985-SR-X.1.3.8.1-2, 1985-SR-X.1.3.8.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.8.1 SR2: the name of a common program may be
      *> referenced by statements in its container and in the programs
      *> contained there, "except that program possessing the common
      *> attribute and any programs contained within it."
      *> The common program S7DCSB calls S7DCSB. The name is not the
      *> common program's own there, so it refers to the separately
      *> compiled program S7DCSB, which displays SEPARATE. Control comes
      *> back to the common program. (A program contained in the common
      *> one is shown in common-program-not-from-within-itself-85.) A
      *> compiler without the exception calls the active common program
      *> again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DCSA.
       PROCEDURE DIVISION.
       P1.
           CALL "S7DCSB".
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DCSB IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "COMMON".
           CALL "S7DCSB".
           DISPLAY "BACK IN COMMON".
       P2.
           EXIT PROGRAM.
       END PROGRAM S7DCSB.
       END PROGRAM S7DCSA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DCSB.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "SEPARATE".
       P2.
           EXIT PROGRAM.
       END PROGRAM S7DCSB.
