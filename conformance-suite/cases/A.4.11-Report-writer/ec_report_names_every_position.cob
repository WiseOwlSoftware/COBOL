      *>--- conformance-case
      *> id: ec_report_names_every_position
      *> rules: [DOC-A.4.11-25]
      *> accept: {from: 2023}
      *> requires: [A.4.11, A.4.12]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 Annex A.4.11: the report writer exception names.
      *> Each name is raised by RAISE, selected by WHEN and USE, checked by
      *> >>TURN and propagated by GOBACK RAISING and EXIT PROGRAM RAISING.
      *> Why it can fail: a name that is refused, not raised or not propagated
      *> changes or removes its USE and WHEN lines.
       >>TURN EC-REPORT-ACTIVE CHECKING ON
       >>TURN EC-REPORT-COLUMN-OVERLAP CHECKING ON
       >>TURN EC-REPORT-FILE-MODE CHECKING ON
       >>TURN EC-REPORT-INACTIVE CHECKING ON
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
       >>TURN EC-REPORT-PAGE-LIMIT CHECKING ON
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       >>TURN EC-REPORT-SUM-SIZE CHECKING ON
       >>TURN EC-REPORT-VARYING CHECKING ON
       >>TURN EC-FLOW-REPORT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECRPTM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-REPORT-ACTIVE.
       D1-P.
           DISPLAY "USE1 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-REPORT-COLUMN-OVERLAP.
       D2-P.
           DISPLAY "USE2 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-REPORT-FILE-MODE.
       D3-P.
           DISPLAY "USE3 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D4 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-REPORT-INACTIVE.
       D4-P.
           DISPLAY "USE4 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D5 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-REPORT-LINE-OVERLAP.
       D5-P.
           DISPLAY "USE5 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D6 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-REPORT-NOT-TERMINATED.
       D6-P.
           DISPLAY "USE6 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D7 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-REPORT-PAGE-LIMIT.
       D7-P.
           DISPLAY "USE7 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D8 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-REPORT-PAGE-WIDTH.
       D8-P.
           DISPLAY "USE8 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D9 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-REPORT-SUM-SIZE.
       D9-P.
           DISPLAY "USE9 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D10 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-REPORT-VARYING.
       D10-P.
           DISPLAY "USE10 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       D11 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-FLOW-REPORT.
       D11-P.
           DISPLAY "USE11 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE 1 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-REPORT-ACTIVE.
           PERFORM
               RAISE EXCEPTION EC-REPORT-ACTIVE
           WHEN EC-REPORT-ACTIVE
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECRPTG" USING K.
           DISPLAY "EXIT".
           CALL "ECRPTX" USING K.
           MOVE 2 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-REPORT-COLUMN-OVERLAP.
           PERFORM
               RAISE EXCEPTION EC-REPORT-COLUMN-OVERLAP
           WHEN EC-REPORT-COLUMN-OVERLAP
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECRPTG" USING K.
           DISPLAY "EXIT".
           CALL "ECRPTX" USING K.
           MOVE 3 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-REPORT-FILE-MODE.
           PERFORM
               RAISE EXCEPTION EC-REPORT-FILE-MODE
           WHEN EC-REPORT-FILE-MODE
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECRPTG" USING K.
           DISPLAY "EXIT".
           CALL "ECRPTX" USING K.
           MOVE 4 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-REPORT-INACTIVE.
           PERFORM
               RAISE EXCEPTION EC-REPORT-INACTIVE
           WHEN EC-REPORT-INACTIVE
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECRPTG" USING K.
           DISPLAY "EXIT".
           CALL "ECRPTX" USING K.
           MOVE 5 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-REPORT-LINE-OVERLAP.
           PERFORM
               RAISE EXCEPTION EC-REPORT-LINE-OVERLAP
           WHEN EC-REPORT-LINE-OVERLAP
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECRPTG" USING K.
           DISPLAY "EXIT".
           CALL "ECRPTX" USING K.
           MOVE 6 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-REPORT-NOT-TERMINATED.
           PERFORM
               RAISE EXCEPTION EC-REPORT-NOT-TERMINATED
           WHEN EC-REPORT-NOT-TERMINATED
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECRPTG" USING K.
           DISPLAY "EXIT".
           CALL "ECRPTX" USING K.
           MOVE 7 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-REPORT-PAGE-LIMIT.
           PERFORM
               RAISE EXCEPTION EC-REPORT-PAGE-LIMIT
           WHEN EC-REPORT-PAGE-LIMIT
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECRPTG" USING K.
           DISPLAY "EXIT".
           CALL "ECRPTX" USING K.
           MOVE 8 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-REPORT-PAGE-WIDTH.
           PERFORM
               RAISE EXCEPTION EC-REPORT-PAGE-WIDTH
           WHEN EC-REPORT-PAGE-WIDTH
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECRPTG" USING K.
           DISPLAY "EXIT".
           CALL "ECRPTX" USING K.
           MOVE 9 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-REPORT-SUM-SIZE.
           PERFORM
               RAISE EXCEPTION EC-REPORT-SUM-SIZE
           WHEN EC-REPORT-SUM-SIZE
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECRPTG" USING K.
           DISPLAY "EXIT".
           CALL "ECRPTX" USING K.
           MOVE 10 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-REPORT-VARYING.
           PERFORM
               RAISE EXCEPTION EC-REPORT-VARYING
           WHEN EC-REPORT-VARYING
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECRPTG" USING K.
           DISPLAY "EXIT".
           CALL "ECRPTX" USING K.
           MOVE 11 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-FLOW-REPORT.
           PERFORM
               RAISE EXCEPTION EC-FLOW-REPORT
           WHEN EC-FLOW-REPORT
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECRPTG" USING K.
           DISPLAY "EXIT".
           CALL "ECRPTX" USING K.
           DISPLAY "END".
           STOP RUN.
       END PROGRAM ECRPTM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECRPTG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION USING K.
       S-P.
           EVALUATE K
             WHEN 1
               GOBACK RAISING EXCEPTION
                   EC-REPORT-ACTIVE
             WHEN 2
               GOBACK RAISING EXCEPTION
                   EC-REPORT-COLUMN-OVERLAP
             WHEN 3
               GOBACK RAISING EXCEPTION
                   EC-REPORT-FILE-MODE
             WHEN 4
               GOBACK RAISING EXCEPTION
                   EC-REPORT-INACTIVE
             WHEN 5
               GOBACK RAISING EXCEPTION
                   EC-REPORT-LINE-OVERLAP
             WHEN 6
               GOBACK RAISING EXCEPTION
                   EC-REPORT-NOT-TERMINATED
             WHEN 7
               GOBACK RAISING EXCEPTION
                   EC-REPORT-PAGE-LIMIT
             WHEN 8
               GOBACK RAISING EXCEPTION
                   EC-REPORT-PAGE-WIDTH
             WHEN 9
               GOBACK RAISING EXCEPTION
                   EC-REPORT-SUM-SIZE
             WHEN 10
               GOBACK RAISING EXCEPTION
                   EC-REPORT-VARYING
             WHEN 11
               GOBACK RAISING EXCEPTION
                   EC-FLOW-REPORT
           END-EVALUATE.
           DISPLAY "NOT REACHED".
       END PROGRAM ECRPTG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECRPTX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION USING K.
       S-P.
           EVALUATE K
             WHEN 1
               EXIT PROGRAM RAISING EXCEPTION
                   EC-REPORT-ACTIVE
             WHEN 2
               EXIT PROGRAM RAISING EXCEPTION
                   EC-REPORT-COLUMN-OVERLAP
             WHEN 3
               EXIT PROGRAM RAISING EXCEPTION
                   EC-REPORT-FILE-MODE
             WHEN 4
               EXIT PROGRAM RAISING EXCEPTION
                   EC-REPORT-INACTIVE
             WHEN 5
               EXIT PROGRAM RAISING EXCEPTION
                   EC-REPORT-LINE-OVERLAP
             WHEN 6
               EXIT PROGRAM RAISING EXCEPTION
                   EC-REPORT-NOT-TERMINATED
             WHEN 7
               EXIT PROGRAM RAISING EXCEPTION
                   EC-REPORT-PAGE-LIMIT
             WHEN 8
               EXIT PROGRAM RAISING EXCEPTION
                   EC-REPORT-PAGE-WIDTH
             WHEN 9
               EXIT PROGRAM RAISING EXCEPTION
                   EC-REPORT-SUM-SIZE
             WHEN 10
               EXIT PROGRAM RAISING EXCEPTION
                   EC-REPORT-VARYING
             WHEN 11
               EXIT PROGRAM RAISING EXCEPTION
                   EC-FLOW-REPORT
           END-EVALUATE.
           DISPLAY "NOT REACHED".
       END PROGRAM ECRPTX.
