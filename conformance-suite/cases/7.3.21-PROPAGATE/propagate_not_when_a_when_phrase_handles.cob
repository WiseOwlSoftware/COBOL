      *>--- conformance-case
      *> id: propagate_not_when_a_when_phrase_handles
      *> rules: [GR-7.3.21.4-2]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:7.3.21.4 GR2: under PROPAGATE ON "any exception
      *> condition raised and not handled by either an exception phrase
      *> or exception processing procedures in that runtime element
      *> shall be propagated". Exception processing procedures are
      *> "procedures within WHEN phrases within an exception-checking
      *> PERFORM statement or within a USE declarative" (§2023:3.70).
      *> P3BPRB handles its division by zero in a WHEN phrase, whose
      *> RESUME statement goes on after the DIVIDE statement
      *> (§2023:14.9.33.4 GR2): nothing is propagated. P3BPRC handles
      *> nothing, and the declarative of P3BPRA runs.
      *> Fails if the condition that the WHEN phrase handles is
      *> propagated too, or if none is.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BPRA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-P.
           DISPLAY "PROPAGATED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "P3BPRB"
           DISPLAY "A AFTER B"
           CALL "P3BPRC"
           DISPLAY "A AFTER C"
           STOP RUN.
       END PROGRAM P3BPRA.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BPRB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               DIVIDE Z INTO 5 GIVING Q
           WHEN EC-SIZE-ZERO-DIVIDE
               DISPLAY "HANDLED BY WHEN"
               RESUME AT NEXT STATEMENT
           END-PERFORM
           DISPLAY "B CONTINUES"
           GOBACK.
       END PROGRAM P3BPRB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BPRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DIVIDE Z INTO 5 GIVING Q
           DISPLAY "C CONTINUES"
           GOBACK.
       END PROGRAM P3BPRC.
