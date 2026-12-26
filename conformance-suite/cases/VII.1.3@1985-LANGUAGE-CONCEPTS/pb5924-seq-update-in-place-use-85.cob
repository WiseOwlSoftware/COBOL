      *>--- conformance-case
      *> id: pb5924-seq-update-in-place-use-85
      *> rules: [1985-GR-VII.1.3.1-p2, 1985-GR-VII.4.5.4-10]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.5.4 GR10: "is not equal to the number of
      *> character positions in the record being replaced"
      *> A sequential file is updated in place: REWRITE of a record
      *> of the same size replaces it; a record of another size is
      *> refused 44.
      *> The file's records are variable length (RECORD IS VARYING,
      *> §1985:II.2.1.4.2) so that the records can differ in size: a
      *> fixed length file "can process only this one record size"
      *> (§1985:II.2.1.4.1), which every record description meets.
      *> Sibling of the withdrawn pb5924-seq-update-in-place-85
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQINPLU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "SEQINPLU.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS.
       01  SREC-A PIC X(10).
       01  SREC-B PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SFILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT SFILE.
           MOVE "AAAAAAAAAA" TO SREC-A.
           WRITE SREC-A.
           MOVE "BBBBBBBBBB" TO SREC-A.
           WRITE SREC-A.
           CLOSE SFILE.
           OPEN I-O SFILE.
           DISPLAY "OPEN I-O " WS-STAT.
           READ SFILE AT END CONTINUE END-READ.
           MOVE "CCCCCCCCCC" TO SREC-A.
           REWRITE SREC-A.
           DISPLAY "REWRITE SAME SIZE " WS-STAT.
           CLOSE SFILE.
           OPEN INPUT SFILE.
           PERFORM UNTIL WS-STAT NOT = "00"
               READ SFILE
                   AT END CONTINUE
                   NOT AT END
                       ADD 1 TO WS-N
                       DISPLAY "REC " SREC-A
               END-READ
           END-PERFORM.
           MOVE WS-N TO WS-N-E
           DISPLAY "RECORDS " WS-N-E.
           CLOSE SFILE.
           OPEN I-O SFILE.
           READ SFILE AT END CONTINUE END-READ.
           MOVE "DDDDD" TO SREC-B.
           REWRITE SREC-B.
           DISPLAY "UNREACHED".
           STOP RUN.
