      *>--- conformance-case
      *> id: same-name-twice-in-one-program-85-control
      *> rules: [1985-SR-X.1.3.8.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of same-name-twice-in-one-program-85: TWICEBC is a
      *> separately compiled program of its own. The TWICEXC of each is
      *> contained in a separately compiled program that does not
      *> contain the other TWICEXC, and each CALL finds the TWICEXC of
      *> its own container.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWICEOC.
       PROCEDURE DIVISION.
       P1.
           CALL "TWICEAC".
           CALL "TWICEBC".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWICEAC.
       PROCEDURE DIVISION.
       P2.
           CALL "TWICEXC".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWICEXC.
       PROCEDURE DIVISION.
       P3.
           DISPLAY "X OF A".
           EXIT PROGRAM.
       END PROGRAM TWICEXC.
       END PROGRAM TWICEAC.
       END PROGRAM TWICEOC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWICEBC.
       PROCEDURE DIVISION.
       P4.
           CALL "TWICEXC".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWICEXC.
       PROCEDURE DIVISION.
       P5.
           DISPLAY "X OF B".
           EXIT PROGRAM.
       END PROGRAM TWICEXC.
       END PROGRAM TWICEBC.
