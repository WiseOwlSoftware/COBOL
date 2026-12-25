      *>--- conformance-case
      *> id: r85-cancel-over-a-never-called-contained-program
      *> rules: [1985-GR-X.5.3.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.3.4 GR8: "No action is taken when an explicit or
      *> implicit CANCEL statement is executed naming a program that
      *> has not been called in this run unit". GR4: "When an explicit
      *> or implicit CANCEL statement is executed, all programs
      *> contained within the program referenced by the CANCEL
      *> statement are also cancelled."
      *> R10CUA contains R10CUB and does not call it before the CANCEL.
      *> That CANCEL reaches the next statement (CANCELLED). R10CUA is
      *> then in its initial state (A 1 again), and R10CUB, called for
      *> the first time, counts from its VALUE (B 1, B 2).
      *> Fails if the CANCEL stops at, or calls, a contained program
      *> that has not been called.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10CUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F PIC X VALUE "N".
       PROCEDURE DIVISION.
       P1.
           CALL "R10CUA" USING F.
           CANCEL "R10CUA".
           DISPLAY "CANCELLED".
           MOVE "Y" TO F.
           CALL "R10CUA" USING F.
           CALL "R10CUA" USING F.
           STOP RUN.
       END PROGRAM R10CUM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10CUA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       LINKAGE SECTION.
       01  L PIC X.
       PROCEDURE DIVISION USING L.
       P1.
           ADD 1 TO N.
           MOVE N TO N-E.
           DISPLAY "A " N-E.
           IF L = "Y" CALL "R10CUB".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10CUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO N.
           MOVE N TO N-E.
           DISPLAY "B " N-E.
           EXIT PROGRAM.
       END PROGRAM R10CUB.
       END PROGRAM R10CUA.
