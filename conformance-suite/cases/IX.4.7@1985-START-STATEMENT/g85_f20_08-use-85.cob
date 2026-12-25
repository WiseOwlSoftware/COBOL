      *>--- conformance-case
      *> id: g85_f20_08-use-85
      *> rules: [1985-GR-IX.4.7.4-1, 1985-GR-IX.4.7.4-3, 1985-GR-IX.4.7.4-5, 1985-GR-IX.4.7.4-6,
      *>    1985-GR-IX.1.3.4-L2.5, 1985-SR-IX.4.7.3-3,
      *>    2014-GR-14.9.26.3-2, 2014-GR-14.9.26.3-6,
      *>    2014-GR-14.9.37.3-4]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.7.4 GR1: "The file referenced by file-name-1 must
      *> be open in the input or I-O mode at the time that the START
      *> statement is executed." §1985:IX.4.7.4 GR3: "The execution of
      *> the START statement does not alter either the content of the
      *> record area or the content of the data item referenced by the
      *> data-name specified in the DEPENDING ON phrase" §1985:IX.4.7.4
      *> GR6: "the invalid key condition exists and the execution of
      *> the START statement is unsuccessful" START on an absent
      *> OPTIONAL input file is unsuccessful with the invalid key
      *> condition (status 23); START on an open file sets the status
      *> (99 to 00) and leaves the record area and the DEPENDING ON
      *> item as they were; START on a file that is not open ends with
      *> status 47 (§1985:IX.1.3.4 GRL2.5f). A use-ends-run test
      *> (kb/Work PB6888): the one critical status is shown inside the
      *> USE procedure, which ends the run unit with STOP RUN, so what
      *> the implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688823.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "PB688823.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               FILE STATUS IS ST.
           SELECT OPTIONAL M ASSIGN TO "PB688823M.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS M-KEY
               FILE STATUS IS ST-M.
       DATA DIVISION.
       FILE SECTION.
       FD X
           RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS
               DEPENDING ON XL.
       01 X-REC.
           02 X-KEY PIC X(4).
           02 X-DATA PIC X(4).
       FD M.
       01 M-REC.
           02 M-KEY PIC X(4).
           02 M-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01 XL PIC 9.
       01 ST PIC XX.
       01 ST-M PIC XX.
       01 XL-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       X-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X.
       X-ERR-P.
           DISPLAY "USE " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-PARA SECTION.
       M-1.
           OPEN INPUT M.
           DISPLAY "M-OPEN=" ST-M.
           MOVE "K001" TO M-KEY.
           MOVE "99" TO ST-M.
           START M KEY IS EQUAL TO M-KEY
               INVALID KEY DISPLAY "S3-INVALID"
               NOT INVALID KEY DISPLAY "S3-NOT-INVALID"
           END-START.
           DISPLAY "S3=" ST-M.
           CLOSE M.
           OPEN OUTPUT X.
           MOVE 6 TO XL.
           MOVE "K001AA" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "W-INVALID" END-WRITE.
           MOVE 8 TO XL.
           MOVE "K002BBBB" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "W-INVALID" END-WRITE.
           CLOSE X.
           OPEN INPUT X.
           MOVE "K002ZZZZ" TO X-REC.
           MOVE 5 TO XL.
           MOVE "99" TO ST.
           START X KEY IS EQUAL TO X-KEY
               INVALID KEY DISPLAY "S1-INVALID"
               NOT INVALID KEY DISPLAY "S1-NOT-INVALID"
           END-START.
           MOVE XL TO XL-E.
           DISPLAY "S1=" ST " " X-REC " " XL-E.
           READ X NEXT RECORD AT END DISPLAY "X-AT-END" END-READ.
           MOVE XL TO XL-E.
           DISPLAY "R1=" ST " " X-REC " " XL-E.
           CLOSE X.
           START X KEY IS EQUAL TO X-KEY.
           STOP RUN.
