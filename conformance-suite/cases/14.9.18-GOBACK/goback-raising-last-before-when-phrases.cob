      *>--- conformance-case
      *> id: goback-raising-last-before-when-phrases
      *> rules: [SR-14.9.18.3-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: strong14-goback-last-in-when
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR5: "The LAST phrase may be specified only
      *> in a declarative procedure or WHEN phrase of a PERFORM
      *> statement." The marked statement is in imperative-statement-1
      *> of an exception-checking PERFORM statement, before its WHEN
      *> phrase, and in no declarative procedure. Fails if the marked
      *> line is accepted in silence, as by a compiler that accepts
      *> LAST anywhere in such a PERFORM statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOLBWM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "GOLBWS"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM GOLBWM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOLBWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION RAISING EC-USER-ONE.
       P1.
           PERFORM
               ADD 1 TO N
<<             GOBACK RAISING LAST EXCEPTION
           WHEN EC-USER-ONE
               DISPLAY "IN WHEN"
           END-PERFORM
           DISPLAY "END OF CALLED".
       END PROGRAM GOLBWS.
