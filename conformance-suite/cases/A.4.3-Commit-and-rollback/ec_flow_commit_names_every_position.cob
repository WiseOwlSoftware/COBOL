      *>--- conformance-case
      *> id: ec_flow_commit_names_every_position
      *> rules: [DOC-A.4.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3, A.4.12]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 Annex A.4.3: the commit and rollback exception names.
      *> Each name is raised by RAISE, selected by WHEN and USE, checked by
      *> >>TURN and propagated by GOBACK RAISING and EXIT PROGRAM RAISING.
      *> Why it can fail: a name that is refused, not raised or not propagated
      *> changes or removes its USE and WHEN lines.
       >>TURN EC-FLOW-APPLY-COMMIT CHECKING ON
       >>TURN EC-FLOW-COMMIT CHECKING ON
       >>TURN EC-FLOW-ROLLBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECCMTM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-FLOW-APPLY-COMMIT.
       D1-P.
           DISPLAY "USE1 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-FLOW-COMMIT.
       D2-P.
           DISPLAY "USE2 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-FLOW-ROLLBACK.
       D3-P.
           DISPLAY "USE3 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE 1 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-FLOW-APPLY-COMMIT.
           PERFORM
               RAISE EXCEPTION EC-FLOW-APPLY-COMMIT
           WHEN EC-FLOW-APPLY-COMMIT
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECCMTG" USING K.
           DISPLAY "EXIT".
           CALL "ECCMTX" USING K.
           MOVE 2 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-FLOW-COMMIT.
           PERFORM
               RAISE EXCEPTION EC-FLOW-COMMIT
           WHEN EC-FLOW-COMMIT
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECCMTG" USING K.
           DISPLAY "EXIT".
           CALL "ECCMTX" USING K.
           MOVE 3 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-FLOW-ROLLBACK.
           PERFORM
               RAISE EXCEPTION EC-FLOW-ROLLBACK
           WHEN EC-FLOW-ROLLBACK
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECCMTG" USING K.
           DISPLAY "EXIT".
           CALL "ECCMTX" USING K.
           DISPLAY "END".
           STOP RUN.
       END PROGRAM ECCMTM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECCMTG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION USING K.
       S-P.
           EVALUATE K
             WHEN 1
               GOBACK RAISING EXCEPTION
                   EC-FLOW-APPLY-COMMIT
             WHEN 2
               GOBACK RAISING EXCEPTION
                   EC-FLOW-COMMIT
             WHEN 3
               GOBACK RAISING EXCEPTION
                   EC-FLOW-ROLLBACK
           END-EVALUATE.
           DISPLAY "NOT REACHED".
       END PROGRAM ECCMTG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECCMTX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION USING K.
       S-P.
           EVALUATE K
             WHEN 1
               EXIT PROGRAM RAISING EXCEPTION
                   EC-FLOW-APPLY-COMMIT
             WHEN 2
               EXIT PROGRAM RAISING EXCEPTION
                   EC-FLOW-COMMIT
             WHEN 3
               EXIT PROGRAM RAISING EXCEPTION
                   EC-FLOW-ROLLBACK
           END-EVALUATE.
           DISPLAY "NOT REACHED".
       END PROGRAM ECCMTX.
