      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-23
      *> rules: [2002-GR-14.8.29.3-23, GR-14.9.30.4-26,
      *>    2014-GR-14.9.29.3-24, 2002-GR-14.8.29.3-18]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-34, A.3-35, A.3-39]
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.3 GR23: records with the same value in an
      *> alternate key that is the key of reference "are made
      *> available in the same order, or, in the case of PREVIOUS, in
      *> the reverse order, in which they are released by execution
      *> of WRITE statements, or by execution of REWRITE statements
      *> that create such duplicate values." Records 1Y, 2X and 3X
      *> are written and record 1 is rewritten as 1X, so it is the
      *> last of the X ones: 2, 3, 1, and backwards from it 3, 2. By
      *> the prime key, or by the order of the first WRITEs, it would
      *> be the first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUPREWR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "duprewr.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               ALTERNATE RECORD KEY IS F-A WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R.
          05 F-K PIC X.
          05 F-A PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "1Y" TO F-R
           WRITE F-R INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE "2X" TO F-R
           WRITE F-R INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE "3X" TO F-R
           WRITE F-R INVALID KEY DISPLAY "INVALID" END-WRITE
           CLOSE F
           OPEN I-O F
           MOVE "1X" TO F-R
           REWRITE F-R INVALID KEY DISPLAY "INVALID" END-REWRITE
           MOVE "X" TO F-A
           START F KEY IS EQUAL TO F-A
               INVALID KEY DISPLAY "INVALID"
           END-START
           DISPLAY "NEXT"
           PERFORM 3 TIMES
               READ F NEXT RECORD AT END DISPLAY "AT END" END-READ
               DISPLAY "  " F-R
           END-PERFORM
           DISPLAY "PREVIOUS"
           PERFORM 2 TIMES
               READ F PREVIOUS RECORD AT END DISPLAY "AT END" END-READ
               DISPLAY "  " F-R
           END-PERFORM
           CLOSE F
           STOP RUN.
