      *>--- conformance-case
      *> id: w85_1985-FMT-X_5_2_2
      *> rules: [1985-FMT-X.5.2.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> 1985-FMT-X.5.2.2 (THE CALL STATEMENT, general
      *>   format): an accepted program of the legal forms.
      *>   Format 1 (CALL literal-1 USING identifier-2 ON
      *>   OVERFLOW ... END-CALL) and format 2 (CALL
      *>   identifier-1 USING BY REFERENCE identifier-2 BY
      *>   CONTENT identifier-2 ON EXCEPTION ... NOT ON
      *>   EXCEPTION ... END-CALL) both translate and run.
      *> Derivation (§1985:X.5.2.4 GR14: "If the BY CONTENT
      *>   phrase is specified or implied for a parameter, the
      *>   called program cannot change the value of this
      *>   parameter as referenced in the CALL statement's
      *>   USING phrase"): CALSUBA moves 123 to its parameter,
      *>   which is passed by reference (§1985:X.5.2.4 GR12:
      *>   "If neither the BY CONTENT nor the BY REFERENCE
      *>   phrase is specified prior to the first parameter,
      *>   the BY REFERENCE phrase is assumed."), so A=123.
      *>   The program exists, so neither ON OVERFLOW nor ON
      *>   EXCEPTION is executed; CALSUBB runs and the NOT ON
      *>   EXCEPTION imperative statement is: NOT EXCEPTION.
      *>   CALSUBB moves its second parameter (B, XYZ) to its
      *>   first (A, by reference): A=XYZ, then moves 789 to
      *>   the second, passed by content, so B stays XYZ.
      *> How it can fail: a compiler that rejects either
      *>   format, passes B by reference (B=789) or executes
      *>   ON OVERFLOW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME  PIC X(7) VALUE "CALSUBB".
       01  WS-A     PIC X(3) VALUE "ABC".
       01  WS-B     PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "CALSUBA" USING WS-A
               ON OVERFLOW DISPLAY "OVERFLOW"
           END-CALL.
           DISPLAY "A=" WS-A.
           CALL WS-NAME USING BY REFERENCE WS-A BY CONTENT WS-B
               ON EXCEPTION DISPLAY "EXCEPTION"
               NOT ON EXCEPTION DISPLAY "NOT EXCEPTION"
           END-CALL.
           DISPLAY "A=" WS-A.
           DISPLAY "B=" WS-B.
           STOP RUN.
       END PROGRAM W85CALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALSUBA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A      PIC X(3).
       PROCEDURE DIVISION USING L-A.
       SUBA-PARA.
           MOVE "123" TO L-A.
           EXIT PROGRAM.
       END PROGRAM CALSUBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALSUBB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A      PIC X(3).
       01  L-B      PIC X(3).
       PROCEDURE DIVISION USING L-A L-B.
       SUBB-PARA.
           MOVE L-B TO L-A.
           MOVE "789" TO L-B.
           EXIT PROGRAM.
       END PROGRAM CALSUBB.
