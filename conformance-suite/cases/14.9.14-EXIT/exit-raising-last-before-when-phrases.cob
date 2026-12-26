      *>--- conformance-case
      *> id: exit-raising-last-before-when-phrases
      *> rules: [SR-14.9.14.3-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: exit-raising-last-before-when-phrases-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR6: "The LAST phrase may be specified only
      *> in a declarative procedure or a WHEN phrase in a PERFORM
      *> statement." The marked statement is in imperative-statement-1
      *> of an exception-checking PERFORM statement, before its WHEN
      *> phrase, and in no declarative procedure. Fails if the marked
      *> line is accepted in silence, as by a compiler that accepts
      *> LAST anywhere in such a PERFORM statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLBWM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "EXLBWS"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM EXLBWM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLBWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION RAISING EC-USER-ONE.
       P1.
           PERFORM
               ADD 1 TO N
<<             EXIT PROGRAM RAISING LAST EXCEPTION
           WHEN EC-USER-ONE
               DISPLAY "IN WHEN"
           END-PERFORM
           DISPLAY "END OF CALLED".
       END PROGRAM EXLBWS.
