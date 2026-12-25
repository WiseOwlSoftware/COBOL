      *>--- conformance-case
      *> id: r85-state-of-an-indirectly-contained-program
      *> rules: [1985-GR-X.5.2.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.4 GR5: a program without the initial attribute, and
      *> each program directly or indirectly contained within it, is in
      *> its initial state the first time it is called within a run unit
      *> and the first time it is called after a CANCEL to it; on all
      *> other entries the state "remains unchanged from its state when
      *> last exited".
      *> R7ESTC is contained in R7ESTB, which is contained in the called
      *> program R7ESTA. Its counter is 1 at the first call, 2 at the
      *> second, and 1 again after the CANCEL of R7ESTA. Fails if the
      *> CANCEL does not reach R7ESTC, or if R7ESTC starts anew at each
      *> call.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ESTM.
       PROCEDURE DIVISION.
       P1.
           CALL "R7ESTA".
           CALL "R7ESTA".
           CANCEL "R7ESTA".
           DISPLAY "CANCELLED".
           CALL "R7ESTA".
           STOP RUN.
       END PROGRAM R7ESTM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ESTA.
       PROCEDURE DIVISION.
       P1.
           CALL "R7ESTB".
       P2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ESTB.
       PROCEDURE DIVISION.
       P1.
           CALL "R7ESTC".
       P2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ESTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO N.
           MOVE N TO N-E.
           DISPLAY "COUNTER " N-E.
       P2.
           EXIT PROGRAM.
       END PROGRAM R7ESTC.
       END PROGRAM R7ESTB.
       END PROGRAM R7ESTA.
