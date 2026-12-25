      *>--- conformance-case
      *> id: strong14_ec_range_perform_varying_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.112, 2014-GR-14.6.12.1.5-T14.87,
      *>    2002-GR-14.5.12.1.5-T14.76]
      *> accept: {from: 2002}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6, Table 13: "EC-RANGE-PERFORM-VARYING | Fatal
      *> | Setting of varied item in PERFORM is negative". The first
      *> PERFORM sets the index from 2. The second sets it from -1,
      *> which raises the condition; its procedure completes normally
      *> and the run unit ends there because the condition is fatal:
      *> were it nonfatal, AFTER THE PERFORM would print.
       >>TURN EC-RANGE-PERFORM-VARYING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PVN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 V PIC S9 VALUE 2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-PERFORM-VARYING.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM VARYING IX FROM V BY 1 UNTIL IX > 3
               DISPLAY "BODY"
           END-PERFORM
           MOVE -1 TO V
           PERFORM VARYING IX FROM V BY 1 UNTIL IX > 3
               DISPLAY "BODY OF THE SECOND"
           END-PERFORM
           DISPLAY "AFTER THE PERFORM"
           STOP RUN.
