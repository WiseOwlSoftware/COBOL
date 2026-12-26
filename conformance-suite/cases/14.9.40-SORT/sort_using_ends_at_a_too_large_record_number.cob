      *>--- conformance-case
      *> id: sort_using_ends_at_a_too_large_record_number
      *> rules: [GR-14.9.40.4-12, GR-9.1.13.4-2,
      *>    2002-GR-14.8.36.3-11, 2014-GR-14.9.36.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:9.1.13.4 GR2 (§2002:9.1.12): the at end
      *> condition '14' of a READ when "the number of significant digits
      *> in the relative record number is larger than the size of the
      *> relative key data item".
      *> §2023:14.9.40.4 GR12b: "Each record is obtained as if a READ
      *> statement with the NEXT phrase, the IGNORING LOCK phrase, and
      *> the AT END phrase had been executed. When the at end condition
      *> exists for file-name-1, the processing for that file connector
      *> is terminated." GR12c: the CLOSE follows.
      *> RL has records 8, 9 and 10 and a RELATIVE KEY of one digit. The
      *> explicit READ of record 10 shows '14'. The SORT then takes the
      *> records 8 and 9, and its CLOSE gives '00'.
      *> Fails if the SORT takes record 10 too, if the status '14' ends
      *> the SORT, or if the FILE STATUS item keeps it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUSE14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RW ASSIGN TO "suse14.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS WK
               FILE STATUS IS WS.
           SELECT RL ASSIGN TO "suse14.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS RK
               FILE STATUS IS RS.
           SELECT SW ASSIGN TO "suse14w.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  RW.
       01  W-REC PIC X(4).
       FD  RL.
       01  R-REC PIC X(4).
       SD  SW.
       01  S-REC.
           05 S-LETTER PIC X.
           05 S-NUMBER PIC 9(3).
       WORKING-STORAGE SECTION.
       01  WS PIC XX.
       01  RS PIC XX.
       01  WK PIC 99.
       01  RK PIC 9.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RW.
           MOVE 8 TO WK.
           MOVE "R008" TO W-REC.
           WRITE W-REC INVALID KEY DISPLAY "BAD 008".
           MOVE 9 TO WK.
           MOVE "R009" TO W-REC.
           WRITE W-REC INVALID KEY DISPLAY "BAD 009".
           MOVE 10 TO WK.
           MOVE "R010" TO W-REC.
           WRITE W-REC INVALID KEY DISPLAY "BAD 010".
           CLOSE RW.
           OPEN INPUT RL.
           READ RL AT END DISPLAY "END " RS.
           READ RL AT END DISPLAY "END " RS.
           READ RL AT END DISPLAY "END " RS.
           CLOSE RL.
           SORT SW ON DESCENDING KEY S-NUMBER
               USING RL OUTPUT PROCEDURE IS RET-S.
           DISPLAY "AFTER " RS.
           STOP RUN.
       RET-S SECTION.
       RET-P.
           RETURN SW AT END DISPLAY "NONE"
               NOT AT END DISPLAY S-REC.
           RETURN SW AT END DISPLAY "NONE"
               NOT AT END DISPLAY S-REC.
           RETURN SW AT END DISPLAY "NONE"
               NOT AT END DISPLAY S-REC.
