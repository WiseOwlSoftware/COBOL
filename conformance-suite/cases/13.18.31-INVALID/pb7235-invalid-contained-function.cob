      *>--- conformance-case
      *> id: pb7235-invalid-contained-function
      *> rules: [GR-13.18.31.4-3, GR-13.18.27.4-2, GR-14.9.50.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The container's GLOBAL R writes INVALID clauses, and its
      *> contained program validates R (§2023:13.18.27.4 GR2). B's
      *> condition activates the user-defined function PB7235TR, which
      *> returns twice its argument; A's activates an intrinsic one.
      *> Stage four evaluates each condition (§2023:13.18.31.4 GR3: the
      *> item is invalid on relation when condition-1 is true), and a
      *> function's value "is determined when the function is referenced
      *> at runtime" (§2023:8.4.3.2.4 GR1), here in the contained
      *> program's VALIDATE statement. Stage five sets the GLOBAL
      *> indicators (§2023:13.18.62.4 GR1).
      *>   R = 70 7: INTEGER (50) < 70 and 2 * 7 = 14 > 10: [RR]
      *>   R = 20 3: 50 < 20 false and 6 > 10 false:          [VV]
      *> (The activation was refused, COBOL7363: kb/Work PB7235.)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7235TR.
       DATA DIVISION.
       LINKAGE SECTION.
       01  ARG           PIC 9.
       01  RES           PIC 99.
       PROCEDURE DIVISION USING ARG RETURNING RES.
           COMPUTE RES = ARG * 2
           GOBACK.
       END FUNCTION PB7235TR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235FO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7235TR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LIM PIC 99 VALUE 50.
       01 R GLOBAL.
          05 A PIC 99 INVALID WHEN FUNCTION INTEGER (LIM) < A.
          05 B PIC 9 INVALID WHEN FUNCTION PB7235TR (B) > 10.
       01 MSGS GLOBAL.
          05 MA PIC X VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR A
                      VALIDATE-STATUS "V" WHEN NO ERROR FOR A.
          05 MB PIC X VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR B
                      VALIDATE-STATUS "V" WHEN NO ERROR FOR B.
       PROCEDURE DIVISION.
           MOVE "707" TO R
           MOVE "**" TO MSGS
           CALL "PB7235FI"
           DISPLAY "[" MSGS "]"
           MOVE "203" TO R
           MOVE "**" TO MSGS
           CALL "PB7235FI"
           DISPLAY "[" MSGS "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235FI.
       PROCEDURE DIVISION.
           VALIDATE R
           GOBACK.
       END PROGRAM PB7235FI.
       END PROGRAM PB7235FO.
