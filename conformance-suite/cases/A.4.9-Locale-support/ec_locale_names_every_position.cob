      *>--- conformance-case
      *> id: ec_locale_names_every_position
      *> rules: [DOC-A.4.9-1]
      *> accept: {from: 2023}
      *> requires: [A.3-25, A.4.9, A.4.12]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 Annex A.4.9: the locale and ordering exception names.
      *> Each name is raised by RAISE, selected by WHEN and USE, checked by
      *> >>TURN and propagated by GOBACK RAISING and EXIT PROGRAM RAISING.
      *> Why it can fail: a name that is refused, not raised or not propagated
      *> changes or removes its USE and WHEN lines.
       >>TURN EC-LOCALE-INCOMPATIBLE CHECKING ON
       >>TURN EC-LOCALE-INVALID CHECKING ON
       >>TURN EC-LOCALE-INVALID-PTR CHECKING ON
       >>TURN EC-LOCALE-MISSING CHECKING ON
       >>TURN EC-LOCALE-SIZE CHECKING ON
       >>TURN EC-ORDER-NOT-SUPPORTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECLOCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-LOCALE-INCOMPATIBLE.
       D1-P.
           DISPLAY "USE1 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-LOCALE-INVALID.
       D2-P.
           DISPLAY "USE2 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-LOCALE-INVALID-PTR.
       D3-P.
           DISPLAY "USE3 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D4 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-LOCALE-MISSING.
       D4-P.
           DISPLAY "USE4 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D5 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-LOCALE-SIZE.
       D5-P.
           DISPLAY "USE5 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D6 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-ORDER-NOT-SUPPORTED.
       D6-P.
           DISPLAY "USE6 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE 1 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-LOCALE-INCOMPATIBLE.
           PERFORM
               RAISE EXCEPTION EC-LOCALE-INCOMPATIBLE
           WHEN EC-LOCALE-INCOMPATIBLE
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECLOCG" USING K.
           DISPLAY "EXIT".
           CALL "ECLOCX" USING K.
           MOVE 2 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-LOCALE-INVALID.
           PERFORM
               RAISE EXCEPTION EC-LOCALE-INVALID
           WHEN EC-LOCALE-INVALID
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECLOCG" USING K.
           DISPLAY "EXIT".
           CALL "ECLOCX" USING K.
           MOVE 3 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-LOCALE-INVALID-PTR.
           PERFORM
               RAISE EXCEPTION EC-LOCALE-INVALID-PTR
           WHEN EC-LOCALE-INVALID-PTR
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECLOCG" USING K.
           DISPLAY "EXIT".
           CALL "ECLOCX" USING K.
           MOVE 4 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-LOCALE-MISSING.
           PERFORM
               RAISE EXCEPTION EC-LOCALE-MISSING
           WHEN EC-LOCALE-MISSING
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECLOCG" USING K.
           DISPLAY "EXIT".
           CALL "ECLOCX" USING K.
           MOVE 5 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-LOCALE-SIZE.
           PERFORM
               RAISE EXCEPTION EC-LOCALE-SIZE
           WHEN EC-LOCALE-SIZE
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECLOCG" USING K.
           DISPLAY "EXIT".
           CALL "ECLOCX" USING K.
           MOVE 6 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-ORDER-NOT-SUPPORTED.
           PERFORM
               RAISE EXCEPTION EC-ORDER-NOT-SUPPORTED
           WHEN EC-ORDER-NOT-SUPPORTED
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECLOCG" USING K.
           DISPLAY "EXIT".
           CALL "ECLOCX" USING K.
           DISPLAY "END".
           STOP RUN.
       END PROGRAM ECLOCM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECLOCG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION USING K.
       S-P.
           EVALUATE K
             WHEN 1
               GOBACK RAISING EXCEPTION
                   EC-LOCALE-INCOMPATIBLE
             WHEN 2
               GOBACK RAISING EXCEPTION
                   EC-LOCALE-INVALID
             WHEN 3
               GOBACK RAISING EXCEPTION
                   EC-LOCALE-INVALID-PTR
             WHEN 4
               GOBACK RAISING EXCEPTION
                   EC-LOCALE-MISSING
             WHEN 5
               GOBACK RAISING EXCEPTION
                   EC-LOCALE-SIZE
             WHEN 6
               GOBACK RAISING EXCEPTION
                   EC-ORDER-NOT-SUPPORTED
           END-EVALUATE.
           DISPLAY "NOT REACHED".
       END PROGRAM ECLOCG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECLOCX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION USING K.
       S-P.
           EVALUATE K
             WHEN 1
               EXIT PROGRAM RAISING EXCEPTION
                   EC-LOCALE-INCOMPATIBLE
             WHEN 2
               EXIT PROGRAM RAISING EXCEPTION
                   EC-LOCALE-INVALID
             WHEN 3
               EXIT PROGRAM RAISING EXCEPTION
                   EC-LOCALE-INVALID-PTR
             WHEN 4
               EXIT PROGRAM RAISING EXCEPTION
                   EC-LOCALE-MISSING
             WHEN 5
               EXIT PROGRAM RAISING EXCEPTION
                   EC-LOCALE-SIZE
             WHEN 6
               EXIT PROGRAM RAISING EXCEPTION
                   EC-ORDER-NOT-SUPPORTED
           END-EVALUATE.
           DISPLAY "NOT REACHED".
       END PROGRAM ECLOCX.
