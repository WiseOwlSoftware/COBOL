      *>--- conformance-case
      *> id: suite23_record_size_placed_before_output
      *> rules: [GR-13.18.43.4-11]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.43.4 GR11: the program places the number of bytes
      *> of the record in data-name-1 before a RELEASE, REWRITE or
      *> WRITE statement. The number then is the size of the record
      *> (GR13a), whatever the size of the record description, and a
      *> READ or a RETURN gives it back (GR15).
      *> All records are described with ten characters. WRITE: 7 and
      *> 9. REWRITE of the first: 4. RELEASE: 8 and 5, returned in the
      *> order of the key. The item is set to 0 before each READ and
      *> RETURN.
      *> Fails if a statement takes the described size, or the number
      *> an earlier statement left.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23RDEP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s23rdep.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL.
           SELECT S ASSIGN TO "s23rdep.srt".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 3 TO 10 CHARACTERS
           DEPENDING ON W-L.
       01  F-REC PIC X(10).
       SD  S RECORD IS VARYING IN SIZE FROM 3 TO 10 CHARACTERS
           DEPENDING ON W-L.
       01  S-REC.
           05  S-KEY  PIC 9.
           05  S-REST PIC X(9).
       WORKING-STORAGE SECTION.
       01  W-L PIC 99.
       01  W-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "abcdefghij" TO F-REC.
           MOVE 7 TO W-L.
           WRITE F-REC.
           MOVE "ABCDEFGHIJ" TO F-REC.
           MOVE 9 TO W-L.
           WRITE F-REC.
           CLOSE F.
           DISPLAY "WRITE".
           PERFORM SHOW-F.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           MOVE "0123456789" TO F-REC.
           MOVE 4 TO W-L.
           REWRITE F-REC.
           CLOSE F.
           DISPLAY "REWRITE".
           PERFORM SHOW-F.
           DISPLAY "RELEASE".
           SORT S ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS FEED-P
               OUTPUT PROCEDURE IS DRAIN-P.
           STOP RUN.
       SHOW-F.
           OPEN INPUT F.
           PERFORM 2 TIMES
               MOVE 0 TO W-L
               READ F AT END DISPLAY "NO RECORD" END-READ
               MOVE W-L TO W-E
               DISPLAY W-E " " F-REC (1:W-L)
           END-PERFORM.
           CLOSE F.
       FEED-P.
           MOVE "2klmnopqrs" TO S-REC.
           MOVE 8 TO W-L.
           RELEASE S-REC.
           MOVE "1KLMNOPQRS" TO S-REC.
           MOVE 5 TO W-L.
           RELEASE S-REC.
       DRAIN-P.
           PERFORM 2 TIMES
               MOVE 0 TO W-L
               RETURN S AT END DISPLAY "NO RECORD" END-RETURN
               MOVE W-L TO W-E
               DISPLAY W-E " " S-REC (1:W-L)
           END-PERFORM.
