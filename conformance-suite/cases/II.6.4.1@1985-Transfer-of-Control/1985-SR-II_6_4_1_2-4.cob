      *>--- conformance-case
      *> id: 1985-SR-II_6_4_1_2-4
      *> rules: [1985-SR-II.6.4.1.2-4, 1985-SR-II.6.4.1.2-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:II.6.4.1.2 SR4: a calling program may call a program
      *> that is neither common nor separately compiled "if, and only
      *> if, that program is directly contained within the calling
      *> program." OUTER contains INNERA and INNERB, and INNERB
      *> contains INNERC. INNERA may not call its sibling INNERB. OUTER
      *> may call INNERB and INNERB may call INNERC, but OUTER may not
      *> call INNERC, which it contains indirectly.
      *> Fails if a program may call every program it contains, at any
      *> depth, or a sibling.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OUTER START".
           CALL "INNERA".
           CALL "INNERB".
           CALL "INNERC"
               ON EXCEPTION DISPLAY "INNERC NOT CALLABLE"
               NOT ON EXCEPTION DISPLAY "INNERC CALLED".
           DISPLAY "OUTER END".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERA.
       PROCEDURE DIVISION.
       A-PARA.
           DISPLAY "IN INNERA".
           CALL "INNERB"
               ON EXCEPTION DISPLAY "INNERB NOT CALLABLE"
               NOT ON EXCEPTION DISPLAY "INNERB CALLED".
           EXIT PROGRAM.
       END PROGRAM INNERA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERB.
       PROCEDURE DIVISION.
       B-PARA.
           DISPLAY "IN INNERB".
           CALL "INNERC".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERC.
       PROCEDURE DIVISION.
       C-PARA.
           DISPLAY "IN INNERC".
           EXIT PROGRAM.
       END PROGRAM INNERC.
       END PROGRAM INNERB.
       END PROGRAM OUTER.
