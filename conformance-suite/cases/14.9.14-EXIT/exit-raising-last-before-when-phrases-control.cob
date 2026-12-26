      *>--- conformance-case
      *> id: exit-raising-last-before-when-phrases-control
      *> rules: [SR-14.9.14.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of exit-raising-last-before-when-phrases: the same
      *> program with the marked statement in the WHEN phrase. The
      *> addition raises no exception condition, so the WHEN phrase is
      *> not executed, and the called program runs to its end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLBKM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "EXLBKS"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM EXLBKM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLBKS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION RAISING EC-USER-ONE.
       P1.
           PERFORM
               ADD 1 TO N
           WHEN EC-USER-ONE
               DISPLAY "IN WHEN"
<<             EXIT PROGRAM RAISING LAST EXCEPTION
           END-PERFORM
           DISPLAY "END OF CALLED".
       END PROGRAM EXLBKS.
