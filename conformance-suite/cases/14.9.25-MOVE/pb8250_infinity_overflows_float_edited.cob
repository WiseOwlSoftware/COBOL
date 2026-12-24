      *>--- conformance-case
      *> id: pb8250_infinity_overflows_float_edited
      *> rules: [GR-14.9.25.4-6, 2014-GR-14.9.24.3-6]
      *> accept: {from: 2014}
      *> requires: [A.3-1, A.3-17, A.3-22, A.3-46, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB8250. An infinity is farther from zero than any PICTURE of a
      *> floating-point numeric-edited item permits.
      *> MOVE, 14.9.25.4 rule 6 d) 4) a: EC-DATA-OVERFLOW is set to
      *>   exist. The content is then undefined, so it is not shown.
      *> COMPUTE, 14.7.5 case 3: the size error condition exists. The
      *>   resultant keeps its value and ON SIZE ERROR is executed.
      *> A declarative or an ON SIZE ERROR phrase takes the condition,
      *> so the run unit goes on. FLOAT-LONG has no standard usage and
      *> checking for EC-DATA-NOT-FINITE is off: neither sender is the
      *> subject of that condition.
       >>TURN EC-DATA-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8250A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I FLOAT-LONG.
       01 M FLOAT-LONG.
       01 B FLOAT-BINARY-64.
       01 S FLOAT-SHORT.
       01 EF PIC +9.99E+99.
       01 EW PIC -9.9(5)E+9999.
       01 EU PIC 9.9E+9.
       01 EZ PIC +9.99E+99 BLANK WHEN ZERO.
       01 WHAT PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-OVERFLOW.
       H-P.
           DISPLAY WHAT FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 1.0E+300 TO I.
           PERFORM MAKE-INF.
           MOVE "ITEM" TO WHAT.
           MOVE I TO EF.
           MOVE "NEGATIVE" TO WHAT.
           MOVE M TO EF.
           MOVE "WIDE" TO WHAT.
           MOVE I TO EW.
           MOVE "UNSIGNED" TO WHAT.
           MOVE M TO EU.
           MOVE "BLANK" TO WHAT.
           MOVE I TO EZ.
           MOVE "BINARY-64" TO WHAT.
           MOVE B TO EF.
           MOVE "SHORT" TO WHAT.
           MOVE S TO EF.
           MOVE "FUNCTION" TO WHAT.
           MOVE FUNCTION SQRT (I) TO EF.
           MOVE 1.5 TO EF EZ.
           COMPUTE EF = I
             ON SIZE ERROR DISPLAY "SIZE ERROR " EF
             NOT ON SIZE ERROR DISPLAY "NONE"
           END-COMPUTE.
           COMPUTE EF EZ = M - 1
             ON SIZE ERROR DISPLAY "SIZE ERROR " EF " " EZ
             NOT ON SIZE ERROR DISPLAY "NONE"
           END-COMPUTE.
           COMPUTE EF = FUNCTION SQRT (I)
             ON SIZE ERROR DISPLAY "SIZE ERROR " EF
             NOT ON SIZE ERROR DISPLAY "NONE"
           END-COMPUTE.
           ADD I 1 GIVING EF
             ON SIZE ERROR DISPLAY "SIZE ERROR " EF
             NOT ON SIZE ERROR DISPLAY "NONE"
           END-ADD.
           STOP RUN.
       MAKE-INF.
           COMPUTE I = I * I.
           COMPUTE M = 0 - I.
           MOVE I TO B.
           MOVE I TO S.
