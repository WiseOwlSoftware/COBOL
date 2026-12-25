      *>--- conformance-case
      *> id: suite14_inspect_zero_length_successful
      *> rules: [2014-GR-14.9.21.3-2, GR-14.9.22.4-2,
      *>    2002-GR-14.8.21.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.21.3 GR2 (§2023:14.9.22.4 GR2): when identifier-1
      *> is a zero-length item, "the execution of the INSPECT statement
      *> is successful" and "control is immediately transferred to the
      *> end of the INSPECT statement." G has no occurrence while N is
      *> 0. In 2002 (§2002:14.8.21.3 GR1) "execution of the INSPECT
      *> statement terminates immediately."
      *> Every exception condition is checked and a declarative takes
      *> each, so that ENDED without EXCEPTION shows the success. The
      *> tally keeps its 7.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WAA026C7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  G.
           02  E PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01  CNT PIC 99 VALUE 7.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       D-P.
           DISPLAY "EXCEPTION " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           INSPECT G TALLYING CNT FOR CHARACTERS
           MOVE CNT TO CNT-E
           DISPLAY "TALLYING ENDED" CNT-E
           INSPECT G REPLACING CHARACTERS BY "X"
           DISPLAY "REPLACING ENDED"
           INSPECT G TALLYING CNT FOR ALL "A"
               REPLACING ALL "A" BY "B"
           MOVE CNT TO CNT-E
           DISPLAY "BOTH ENDED" CNT-E
           INSPECT G CONVERTING "A" TO "B"
           DISPLAY "CONVERTING ENDED"
           STOP RUN.
