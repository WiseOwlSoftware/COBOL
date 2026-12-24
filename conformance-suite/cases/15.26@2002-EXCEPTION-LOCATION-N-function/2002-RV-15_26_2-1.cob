      *>--- conformance-case
      *> id: 2002-RV-15_26_2-1
      *> rules: [2002-RV-15.26.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.26.2 RV1: "If the LOCATION option of the TURN
      *> directive that enabled checking for the exception condition
      *> associated with the last exception status is not specified
      *> and the implementor does not save the location information,
      *> the returned value is one national space character." The
      *> TURN has no LOCATION option. For an implementor that saves
      *> the information all the same the text gives no form, so the
      *> value is one national space, or a longer value that is not
      *> all spaces; two or more spaces, or no character at all, is
      *> wrong.
           >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCNONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       01 LOC PIC N(80).
       01 LEN PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO X
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-ADD
           MOVE FUNCTION EXCEPTION-LOCATION-N TO LOC
           MOVE FUNCTION LENGTH (FUNCTION EXCEPTION-LOCATION-N) TO LEN
           IF (LEN = 1 AND LOC = SPACES) OR (LEN > 1 AND LOC NOT =
                  SPACES)
               DISPLAY "ONE SPACE OR A SAVED LOCATION OK"
           ELSE
               DISPLAY "ONE SPACE OR A SAVED LOCATION WRONG"
           END-IF
           STOP RUN.
