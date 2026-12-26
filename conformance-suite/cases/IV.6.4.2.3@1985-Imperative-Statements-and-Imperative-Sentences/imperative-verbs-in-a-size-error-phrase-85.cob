      *>--- conformance-case
      *> id: imperative-verbs-in-a-size-error-phrase-85
      *> rules: [1985-SR-IV.6.4.2.3.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.2.3.1 lists the imperative verbs. A statement of
      *> each may stand where a format has imperative-statement, here
      *> in the ON SIZE ERROR phrase of ADD 1 TO N, where N is 9 and
      *> has one digit, so the phrase is executed and N stays 9. The
      *> verbs of this test are OPEN, CLOSE, MERGE, SORT, RELEASE,
      *> INITIALIZE, INSPECT, SET, ACCEPT, PERFORM, CANCEL, EXIT
      *> (PROGRAM), ALTER, GO TO and STOP; the lines show the effect of
      *> each. MERGED: M1 has 1 and 3, M2 has 2. SORTED: 5, 4 and 6 are
      *> released. IMPSUB counts its calls: 1, 2, and 1 again after the
      *> CANCEL. A compiler that leaves a verb out of its imperative
      *> statements refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPVERBS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M1 ASSIGN TO "IMPVERB1.DAT".
           SELECT M2 ASSIGN TO "IMPVERB2.DAT".
           SELECT G ASSIGN TO "IMPVERBG.DAT".
           SELECT SW ASSIGN TO "IMPVERBW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  M1.
       01  M1-R PIC X(4).
       FD  M2.
       01  M2-R PIC X(4).
       FD  G.
       01  G-R PIC X(4).
       SD  SW.
       01  SW-R.
           05  SW-K PIC 9.
           05  FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 9.
       01  A PIC X(3) VALUE "OLD".
       01  B PIC X(3) VALUE "XAX".
       01  D PIC X(6) VALUE "NODATE".
       01  T VALUE "PQR".
           05  T-E PIC X OCCURS 3 TIMES INDEXED BY I.
       01  ENDED PIC X VALUE "N".
       PROCEDURE DIVISION.
       M SECTION.
       M-P.
           ADD 1 TO N
               ON SIZE ERROR
                   OPEN OUTPUT M1 M2
                   MOVE "1 M1" TO M1-R
                   WRITE M1-R
                   MOVE "3 M1" TO M1-R
                   WRITE M1-R
                   MOVE "2 M2" TO M2-R
                   WRITE M2-R
                   CLOSE M1 M2
                   MERGE SW ON ASCENDING KEY SW-K
                       USING M1 M2
                       GIVING G
                   DISPLAY "MERGED"
           END-ADD.
           PERFORM SHOW-G.
           ADD 1 TO N
               ON SIZE ERROR
                   SORT SW ON DESCENDING KEY SW-K
                       INPUT PROCEDURE IS FEED
                       GIVING G
                   DISPLAY "SORTED"
           END-ADD.
           PERFORM SHOW-G.
           SET I TO 1.
           ADD 1 TO N
               ON SIZE ERROR
                   INITIALIZE A
                   INSPECT B REPLACING ALL "X" BY "Y"
                   SET I TO 2
                   ACCEPT D FROM DATE
                   PERFORM PERFORMED-P
                   DISPLAY "[" A "] " B " " T-E (I)
           END-ADD.
           IF D NUMERIC
               DISPLAY "DATE"
           ELSE
               DISPLAY "NO DATE".
           CALL "IMPSUB".
           CALL "IMPSUB".
           ADD 1 TO N
               ON SIZE ERROR
                   CANCEL "IMPSUB"
                   DISPLAY "CANCELED"
           END-ADD.
           CALL "IMPSUB".
           ADD 1 TO N
               ON SIZE ERROR
                   ALTER WAY-P TO PROCEED TO NEW-P
           END-ADD.
       WAY-P.
           GO TO OLD-P.
       OLD-P.
           DISPLAY "NOT ALTERED".
       NEW-P.
           DISPLAY "ALTERED".
           ADD 1 TO N
               ON SIZE ERROR
                   GO TO LAST-P
           END-ADD.
           DISPLAY "NOT GONE".
       LAST-P.
           ADD 1 TO N
               ON SIZE ERROR
                   DISPLAY "STOP"
                   STOP RUN
           END-ADD.
           DISPLAY "NOT STOPPED".
           STOP RUN.
       PERFORMED-P.
           DISPLAY "PERFORMED".
       SHOW-G.
           MOVE "N" TO ENDED.
           OPEN INPUT G.
           PERFORM UNTIL ENDED = "Y"
               READ G
                   AT END MOVE "Y" TO ENDED
                   NOT AT END DISPLAY G-R
               END-READ
           END-PERFORM.
           CLOSE G.
       FEED SECTION.
       FEED-P.
           ADD 1 TO N
               ON SIZE ERROR
                   MOVE "5 SW" TO SW-R
                   RELEASE SW-R
                   MOVE "4 SW" TO SW-R
                   RELEASE SW-R
                   MOVE "6 SW" TO SW-R
                   RELEASE SW-R
           END-ADD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 9.
       01  C PIC 9 VALUE 0.
       01  C-E PIC Z9.
       PROCEDURE DIVISION.
       S-P.
           ADD 1 TO C.
           MOVE C TO C-E.
           DISPLAY "CALL" C-E.
           ADD 1 TO N
               ON SIZE ERROR
                   EXIT PROGRAM
           END-ADD.
           DISPLAY "NOT LEFT".
       END PROGRAM IMPSUB.
       END PROGRAM IMPVERBS.
