      *>--- conformance-case
      *> id: 2002-RV-15_27_2-1
      *> rules: [2002-RV-15.27.2-1, 2014-RV-15.29.2-1]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:15.27.2 RV1: "If the LOCATION option of the TURN
      *> directive that enabled checking for the exception condition
      *> associated with the last exception status is not specified
      *> and the implementor does not save the location information,
      *> the returned value is 31 spaces." The TURN has no LOCATION
      *> option. An implementor that saves the information all the
      *> same has a statement to name, ADD, so the value is 31 spaces
      *> or begins with ADD; the name of any other statement, or a
      *> value of another length, is wrong.
      *> §2014:15.29.2 RV1 is the same rule.
           >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STMNONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       01 STM PIC X(31).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO X
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-ADD
           MOVE FUNCTION EXCEPTION-STATEMENT TO STM
           IF STM = SPACES OR STM (1:3) = "ADD"
               DISPLAY "SPACES OR NAME OK"
           ELSE
               DISPLAY "SPACES OR NAME WRONG"
           END-IF
           IF FUNCTION LENGTH (FUNCTION EXCEPTION-STATEMENT) = 31
               DISPLAY "LENGTH 31 OK"
           ELSE
               DISPLAY "LENGTH 31 WRONG"
           END-IF
           STOP RUN.
