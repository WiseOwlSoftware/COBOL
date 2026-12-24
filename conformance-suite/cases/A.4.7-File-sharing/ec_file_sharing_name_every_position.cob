      *>--- conformance-case
      *> id: ec_file_sharing_name_every_position
      *> rules: [DOC-A.4.7-7]
      *> accept: {from: 2023}
      *> requires: [A.4.7, A.4.12]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 Annex A.4.7: the file sharing exception name.
      *> Each name is raised by RAISE, selected by WHEN and USE, checked by
      *> >>TURN and propagated by GOBACK RAISING and EXIT PROGRAM RAISING.
      *> Why it can fail: a name that is refused, not raised or not propagated
      *> changes or removes its USE and WHEN lines.
       >>TURN EC-I-O-FILE-SHARING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSHRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-I-O-FILE-SHARING.
       D1-P.
           DISPLAY "USE1 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE 1 TO K.
           DISPLAY "RAISE".
           RAISE EXCEPTION EC-I-O-FILE-SHARING.
           PERFORM
               RAISE EXCEPTION EC-I-O-FILE-SHARING
           WHEN EC-I-O-FILE-SHARING
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "GOBACK".
           CALL "ECSHRG" USING K.
           DISPLAY "EXIT".
           CALL "ECSHRX" USING K.
           DISPLAY "END".
           STOP RUN.
       END PROGRAM ECSHRM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSHRG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION USING K.
       S-P.
           EVALUATE K
             WHEN 1
               GOBACK RAISING EXCEPTION
                   EC-I-O-FILE-SHARING
           END-EVALUATE.
           DISPLAY "NOT REACHED".
       END PROGRAM ECSHRG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSHRX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 99.
       PROCEDURE DIVISION USING K.
       S-P.
           EVALUATE K
             WHEN 1
               EXIT PROGRAM RAISING EXCEPTION
                   EC-I-O-FILE-SHARING
           END-EVALUATE.
           DISPLAY "NOT REACHED".
       END PROGRAM ECSHRX.
