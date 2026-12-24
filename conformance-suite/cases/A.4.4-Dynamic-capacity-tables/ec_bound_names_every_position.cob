      *>--- conformance-case
      *> id: ec_bound_names_every_position
      *> rules: [DOC-A.4.4-1]
      *> accept: {from: 2023}
      *> requires: [A.4.4, A.4.12]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 Annex A.4.4: the dynamic-capacity table exception names.
      *> Each name is raised by RAISE, selected by WHEN and USE, checked by
      *> >>TURN and propagated by GOBACK RAISING and EXIT PROGRAM RAISING.
      *> Why it can fail: a name that is refused, not raised or not propagated
      *> changes or removes its USE and WHEN lines.
       >>TURN EC-BOUND-OVERFLOW CHECKING ON
       >>TURN EC-BOUND-SET CHECKING ON
       >>TURN EC-BOUND-TABLE-LIMIT CHECKING ON
       >>TURN EC-FLOW-SEARCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECDYNM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-BOUND-OVERFLOW.
       D1-P.
           DISPLAY "USE1 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-BOUND-SET.
       D2-P.
           DISPLAY "USE2 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-BOUND-TABLE-LIMIT.
       D3-P.
           DISPLAY "USE3 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D4 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-FLOW-SEARCH.
       D4-P.
           DISPLAY "USE4 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE 1 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-BOUND-OVERFLOW.
           PERFORM
               RAISE EXCEPTION EC-BOUND-OVERFLOW
           WHEN EC-BOUND-OVERFLOW
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECDYNG" USING K.
           DISPLAY "EXIT".
           CALL "ECDYNX" USING K.
           MOVE 2 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-BOUND-SET.
           PERFORM
               RAISE EXCEPTION EC-BOUND-SET
           WHEN EC-BOUND-SET
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECDYNG" USING K.
           DISPLAY "EXIT".
           CALL "ECDYNX" USING K.
           MOVE 3 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-BOUND-TABLE-LIMIT.
           PERFORM
               RAISE EXCEPTION EC-BOUND-TABLE-LIMIT
           WHEN EC-BOUND-TABLE-LIMIT
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECDYNG" USING K.
           DISPLAY "EXIT".
           CALL "ECDYNX" USING K.
           MOVE 4 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-FLOW-SEARCH.
           PERFORM
               RAISE EXCEPTION EC-FLOW-SEARCH
           WHEN EC-FLOW-SEARCH
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECDYNG" USING K.
           DISPLAY "EXIT".
           CALL "ECDYNX" USING K.
           DISPLAY "END".
           STOP RUN.
       END PROGRAM ECDYNM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECDYNG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION USING K.
       S-P.
           EVALUATE K
             WHEN 1
               GOBACK RAISING EXCEPTION
                   EC-BOUND-OVERFLOW
             WHEN 2
               GOBACK RAISING EXCEPTION
                   EC-BOUND-SET
             WHEN 3
               GOBACK RAISING EXCEPTION
                   EC-BOUND-TABLE-LIMIT
             WHEN 4
               GOBACK RAISING EXCEPTION
                   EC-FLOW-SEARCH
           END-EVALUATE.
           DISPLAY "NOT REACHED".
       END PROGRAM ECDYNG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECDYNX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION USING K.
       S-P.
           EVALUATE K
             WHEN 1
               EXIT PROGRAM RAISING EXCEPTION
                   EC-BOUND-OVERFLOW
             WHEN 2
               EXIT PROGRAM RAISING EXCEPTION
                   EC-BOUND-SET
             WHEN 3
               EXIT PROGRAM RAISING EXCEPTION
                   EC-BOUND-TABLE-LIMIT
             WHEN 4
               EXIT PROGRAM RAISING EXCEPTION
                   EC-FLOW-SEARCH
           END-EVALUATE.
           DISPLAY "NOT REACHED".
       END PROGRAM ECDYNX.
