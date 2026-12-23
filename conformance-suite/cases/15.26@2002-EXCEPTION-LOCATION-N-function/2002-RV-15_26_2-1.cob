      *>--- conformance-case
      *> id: 2002-RV-15_26_2-1
      *> rules: [2002-RV-15.26.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.26.2 1): "If the LOCATION option of the TURN
      *> directive that enabled checking for the exception condition
      *> associated with the last exception status is not specified
      *> and the implementor does not save the location information,
      *> the returned value is one national space character." The
      *> TURN has no LOCATION option. An implementor may save the
      *> information all the same, so the value is one national
      *> space, or a location that begins with the program's name and
      *> "; " (2 b); no other value is right.
           >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCNONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       01 LOC PIC N(80).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO X
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-ADD
           MOVE FUNCTION EXCEPTION-LOCATION-N TO LOC
           IF (FUNCTION LENGTH (FUNCTION EXCEPTION-LOCATION-N) = 1
                  AND LOC (1:1) = N" ") OR LOC (1:9) = N"LOCNONE; "
               DISPLAY "SPACE OR LOCATION OK"
           ELSE
               DISPLAY "SPACE OR LOCATION WRONG"
           END-IF
           STOP RUN.
