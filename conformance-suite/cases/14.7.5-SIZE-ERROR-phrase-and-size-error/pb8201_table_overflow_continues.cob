*>--- conformance-case
*> id: pb8201_table_overflow_continues
*> rules: [GR-14.7.5-p2, 2014-GR-14.7.4-p2, GR-8.5.1.9.6-1,
*>    2014-GR-8.5.1.6.3.6-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> kb/Work PB8201. 14.7.5 p2 (14.7.4 in 2014) ends an arithmetic statement
*> at an exception condition of item identification, and "Execution resumes
*> as indicated for that exception condition." For EC-BOUND-OVERFLOW,
*> 8.5.1.9.6 (8.5.1.6.3.6 in 2014) indicates it: if checking "results in the
*> execution of a declarative procedure ... that executes a RESUME statement
*> with the NEXT STATEMENT phrase, the operation shall be allowed to
*> continue". So the sum 5 + 6 is stored in the element past the expected
*> capacity, and the ON phrase does not run. W2 is the same after a
*> declarative that completes normally (14.6.13.1.4 rule 3: "execution
*> continues as specified in the rules for normal execution").
>>TURN EC-BOUND-OVERFLOW CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8201BO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(4) VALUE 7.
01 SA PIC X(4).
01 RS PIC 9 VALUE 0.
01 W.
   05 E PIC 9(4) OCCURS DYNAMIC FROM 2 TO 4.
01 W2.
   05 E2 PIC 9(4) OCCURS DYNAMIC FROM 2 TO 4.
PROCEDURE DIVISION.
DECLARATIVES.
S1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-OVERFLOW.
P1.
    DISPLAY "  DECL " FUNCTION EXCEPTION-STATUS.
    IF RS = 1 RESUME AT NEXT STATEMENT END-IF.
END DECLARATIVES.
M SECTION.
MP.
    MOVE 1 TO RS
    MOVE 7 TO A
    DISPLAY "RESUME"
    ADD 5 6 GIVING E(5)
      ON SIZE ERROR DISPLAY "  ON"
    END-ADD
    MOVE E(5) TO SA DISPLAY "  E=" SA
    MOVE 0 TO RS
    MOVE 7 TO A
    DISPLAY "NORMAL"
    ADD 5 6 GIVING E2(5)
      ON SIZE ERROR DISPLAY "  ON"
    END-ADD
    MOVE E2(5) TO SA DISPLAY "  E=" SA
    STOP RUN.
END PROGRAM PB8201BO.
