      *>--- conformance-case
      *> id: common-program-not-from-within-itself-85
      *> rules: [1985-SR-II.6.4.1.2-3, 1985-SR-X.1.3.8.1-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:II.6.4.1.2 SR3: a common program may be called from any
      *> program its container contains, "unless the calling program is
      *> itself contained within the program possessing the common
      *> attribute". CPNWMID calls CPNWC1: that is the common program
      *> beside it, "INNER C1". CPNWSUB, contained in the common
      *> program, calls CPNWC1 as well, and there the name is not the
      *> common program's: it is that of the separately compiled
      *> CPNWC1, "OUTERMOST C1", which nothing has called before;
      *> control comes back, "BACK IN SUB". CPNWDEP is contained in
      *> CPNWSUB, so it too is contained within the common program,
      *> indirectly: its call gives a second "OUTERMOST C1". A compiler
      *> without the exception, or with one for the directly contained
      *> program alone, calls the common program again while it is
      *> active.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPNWOUT.
       PROCEDURE DIVISION.
       P-1.
           CALL "CPNWMID".
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPNWC1 IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       C-1.
           DISPLAY "INNER C1".
           CALL "CPNWSUB".
       C-2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPNWSUB.
       PROCEDURE DIVISION.
       S-1.
           CALL "CPNWC1".
           CALL "CPNWDEP".
           DISPLAY "BACK IN SUB".
       S-2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPNWDEP.
       PROCEDURE DIVISION.
       D-1.
           CALL "CPNWC1".
       D-2.
           EXIT PROGRAM.
       END PROGRAM CPNWDEP.
       END PROGRAM CPNWSUB.
       END PROGRAM CPNWC1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPNWMID.
       PROCEDURE DIVISION.
       M-1.
           CALL "CPNWC1".
       M-2.
           EXIT PROGRAM.
       END PROGRAM CPNWMID.
       END PROGRAM CPNWOUT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPNWC1.
       PROCEDURE DIVISION.
       O-1.
           DISPLAY "OUTERMOST C1".
       O-2.
           EXIT PROGRAM.
       END PROGRAM CPNWC1.
