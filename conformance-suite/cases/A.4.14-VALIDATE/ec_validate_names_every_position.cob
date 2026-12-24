      *>--- conformance-case
      *> id: ec_validate_names_every_position
      *> rules: [DOC-A.4.14-10]
      *> accept: {from: 2023}
      *> requires: [A.4.12, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 Annex A.4.14: the VALIDATE exception names.
      *> Each name is raised by RAISE, selected by WHEN and USE, checked by
      *> >>TURN and propagated by GOBACK RAISING and EXIT PROGRAM RAISING.
      *> Why it can fail: a name that is refused, not raised or not propagated
      *> changes or removes its USE and WHEN lines.
       >>TURN EC-VALIDATE-CONTENT CHECKING ON
       >>TURN EC-VALIDATE-FORMAT CHECKING ON
       >>TURN EC-VALIDATE-RELATION CHECKING ON
       >>TURN EC-VALIDATE-VARYING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECVALM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-VALIDATE-CONTENT.
       D1-P.
           DISPLAY "USE1 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-VALIDATE-FORMAT.
       D2-P.
           DISPLAY "USE2 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-VALIDATE-RELATION.
       D3-P.
           DISPLAY "USE3 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D4 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-VALIDATE-VARYING.
       D4-P.
           DISPLAY "USE4 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE 1 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-VALIDATE-CONTENT.
           PERFORM
               RAISE EXCEPTION EC-VALIDATE-CONTENT
           WHEN EC-VALIDATE-CONTENT
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECVALG" USING K.
           DISPLAY "EXIT".
           CALL "ECVALX" USING K.
           MOVE 2 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-VALIDATE-FORMAT.
           PERFORM
               RAISE EXCEPTION EC-VALIDATE-FORMAT
           WHEN EC-VALIDATE-FORMAT
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECVALG" USING K.
           DISPLAY "EXIT".
           CALL "ECVALX" USING K.
           MOVE 3 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-VALIDATE-RELATION.
           PERFORM
               RAISE EXCEPTION EC-VALIDATE-RELATION
           WHEN EC-VALIDATE-RELATION
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECVALG" USING K.
           DISPLAY "EXIT".
           CALL "ECVALX" USING K.
           MOVE 4 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-VALIDATE-VARYING.
           PERFORM
               RAISE EXCEPTION EC-VALIDATE-VARYING
           WHEN EC-VALIDATE-VARYING
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECVALG" USING K.
           DISPLAY "EXIT".
           CALL "ECVALX" USING K.
           DISPLAY "END".
           STOP RUN.
       END PROGRAM ECVALM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECVALG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION USING K.
       S-P.
           EVALUATE K
             WHEN 1
               GOBACK RAISING EXCEPTION
                   EC-VALIDATE-CONTENT
             WHEN 2
               GOBACK RAISING EXCEPTION
                   EC-VALIDATE-FORMAT
             WHEN 3
               GOBACK RAISING EXCEPTION
                   EC-VALIDATE-RELATION
             WHEN 4
               GOBACK RAISING EXCEPTION
                   EC-VALIDATE-VARYING
           END-EVALUATE.
           DISPLAY "NOT REACHED".
       END PROGRAM ECVALG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECVALX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION USING K.
       S-P.
           EVALUATE K
             WHEN 1
               EXIT PROGRAM RAISING EXCEPTION
                   EC-VALIDATE-CONTENT
             WHEN 2
               EXIT PROGRAM RAISING EXCEPTION
                   EC-VALIDATE-FORMAT
             WHEN 3
               EXIT PROGRAM RAISING EXCEPTION
                   EC-VALIDATE-RELATION
             WHEN 4
               EXIT PROGRAM RAISING EXCEPTION
                   EC-VALIDATE-VARYING
           END-EVALUATE.
           DISPLAY "NOT REACHED".
       END PROGRAM ECVALX.
