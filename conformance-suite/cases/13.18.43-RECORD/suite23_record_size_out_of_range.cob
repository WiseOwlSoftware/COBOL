      *>--- conformance-case
      *> id: suite23_record_size_out_of_range
      *> rules: [GR-13.18.43.4-14, GR-13.18.43.4-7,
      *>    GR-14.6.13.1.6-T13.146, GR-13.18.43.4-9]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR14: a number of bytes less than integer-2
      *> or greater than integer-3 raises EC-I-O-LOGIC-ERROR in a
      *> WRITE or REWRITE statement and EC-SORT-MERGE-RELEASE in a
      *> RELEASE statement, and the statement is unsuccessful.
      *> The files have records of 3 to 8 characters. Each statement
      *> is executed with 2 and with 9; its USE procedure shows the
      *> condition and resumes at the next statement. Then the file is
      *> read: it has only the record of 5 characters written first,
      *> so no WRITE added a record and no REWRITE changed it.
      *> Each RELEASE is the last statement of its input procedure.
      *> Fails if a size out of the range is accepted, or raises
      *> another condition, or a record is written all the same.
       >>TURN EC-I-O EC-SORT-MERGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23RRNG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s23rrng.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS W-FS.
           SELECT S ASSIGN TO "s23rrng.srt".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
           DEPENDING ON W-L.
       01  F-REC PIC X(8).
       SD  S RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
           DEPENDING ON W-L.
       01  S-REC.
           05  S-KEY  PIC 9.
           05  S-REST PIC X(7).
       WORKING-STORAGE SECTION.
       01  W-FS   PIC XX.
       01  W-L    PIC 99.
       01  W-S    PIC 99.
       01  W-E    PIC Z9.
       01  W-WHAT PIC X(7).
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-ERR-P.
           MOVE W-L TO W-E.
           IF FUNCTION EXCEPTION-STATUS = "EC-I-O-LOGIC-ERROR"
               DISPLAY W-WHAT W-E " LOGIC ERROR " W-FS
           ELSE
               DISPLAY W-WHAT W-E " ANOTHER CONDITION " W-FS
           END-IF.
           RESUME AT NEXT STATEMENT.
       S-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RELEASE.
       S-ERR-P.
           MOVE W-L TO W-E.
           DISPLAY W-WHAT W-E " RELEASE CONDITION".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "abcdefgh" TO F-REC.
           MOVE 5 TO W-L.
           WRITE F-REC.
           MOVE "WRITE" TO W-WHAT.
           MOVE "ABCDEFGH" TO F-REC.
           MOVE 2 TO W-L.
           WRITE F-REC.
           MOVE "ABCDEFGH" TO F-REC.
           MOVE 9 TO W-L.
           WRITE F-REC.
           CLOSE F.
           MOVE "REWRITE" TO W-WHAT.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           MOVE "ABCDEFGH" TO F-REC.
           MOVE 2 TO W-L.
           REWRITE F-REC.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           MOVE "ABCDEFGH" TO F-REC.
           MOVE 9 TO W-L.
           REWRITE F-REC.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           MOVE W-L TO W-E.
           DISPLAY "RECORD " W-E " " F-REC (1:5).
           READ F
               AT END DISPLAY "NO OTHER RECORD"
               NOT AT END DISPLAY "ANOTHER RECORD"
           END-READ.
           CLOSE F.
           MOVE "RELEASE" TO W-WHAT.
           MOVE 2 TO W-S.
           PERFORM SORT-P.
           MOVE 9 TO W-S.
           PERFORM SORT-P.
           DISPLAY "END".
           STOP RUN.
       SORT-P.
           SORT S ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS FEED-P
               OUTPUT PROCEDURE IS DRAIN-P.
       FEED-P.
           MOVE "1ABCDEFG" TO S-REC.
           MOVE W-S TO W-L.
           RELEASE S-REC.
       DRAIN-P.
           RETURN S
               AT END CONTINUE
               NOT AT END DISPLAY "A RECORD WAS RELEASED"
           END-RETURN.
