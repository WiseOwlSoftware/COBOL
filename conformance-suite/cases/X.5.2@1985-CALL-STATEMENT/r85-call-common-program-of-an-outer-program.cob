      *>--- conformance-case
      *> id: r85-call-common-program-of-an-outer-program
      *> rules: [1985-GR-X.5.2.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.4 GR4 b: "If one of the two programs having the same
      *> name as that specified in the CALL statement possesses the
      *> common attribute and is directly contained within another
      *> program which directly or indirectly contains the program which
      *> includes the CALL statement, that common program is called".
      *> Two programs are named R7ECCS: a common program directly
      *> contained in R7ECCA, and a separately compiled one. R7ECCC,
      *> which calls R7ECCS, is contained in R7ECCB, which is contained
      *> in R7ECCA, so R7ECCA contains the caller indirectly: the common
      *> program is called. The outermost program does not contain the
      *> common one directly, so its CALL reaches the separately compiled
      *> program (c). Fails if the search ends at the program that
      *> directly contains the caller.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ECCO.
       PROCEDURE DIVISION.
       P1.
           CALL "R7ECCA".
           DISPLAY "OUTERMOST PROGRAM CALLS".
           CALL "R7ECCS".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ECCA.
       PROCEDURE DIVISION.
       P1.
           CALL "R7ECCB".
       P2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ECCS IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "COMMON PROGRAM".
       P2.
           EXIT PROGRAM.
       END PROGRAM R7ECCS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ECCB.
       PROCEDURE DIVISION.
       P1.
           CALL "R7ECCC".
       P2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ECCC.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "PROGRAM TWO LEVELS DOWN CALLS".
           CALL "R7ECCS".
       P2.
           EXIT PROGRAM.
       END PROGRAM R7ECCC.
       END PROGRAM R7ECCB.
       END PROGRAM R7ECCA.
       END PROGRAM R7ECCO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ECCS.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "SEPARATELY COMPILED PROGRAM".
       P2.
           EXIT PROGRAM.
       END PROGRAM R7ECCS.
