      *>--- conformance-case
      *> id: 2014-RV-15_28_2-1
      *> rules: [2014-RV-15.28.2-1, 2014-FMT-15.28.1]
      *> accept: [2014]
      *> requires: [A.3-46, A.4.12]
      *> implementor-defined: [204]
      *> source-format: fixed
      *>---
      *> §2014:15.28.2 RV1: if the TURN directive has no LOCATION phrase
      *> "and the implementor does not save the location information,
      *> the returned value is one national space character". Whether he
      *> saves it is his choice, so the test has two outputs: one
      *> national space of the length 1, or a location, which is longer.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOLOCN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           IF FUNCTION EXCEPTION-LOCATION-N = N" "
               DISPLAY "NATIONAL SPACE"
           ELSE
               DISPLAY "OTHER"
           END-IF
           IF FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N) = 1
               DISPLAY "LEN 1"
           ELSE
               DISPLAY "LEN OTHER"
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           ADD 5 TO X
           STOP RUN.
