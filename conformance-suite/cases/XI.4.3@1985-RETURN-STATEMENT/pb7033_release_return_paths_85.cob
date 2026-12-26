      *>--- conformance-case
      *> id: pb7033_release_return_paths_85
      *> rules: [1985-SR-XI.4.3.3-1, 1985-SR-XI.4.3.3-2,
      *>     1985-SR-XI.4.2.3-1, 1985-SR-XI.4.2.3-3, 1985-FMT-XI.4.3.2,
      *>    2014-FMT-14.9.32.1, FMT-14.9.34.2, 2002-FMT-14.8.32.1,
      *>    SR-14.9.32.3-1, 2002-GR-14.6.1-p1, 2014-GR-14.7.1-p1,
      *>    GR-14.7.2-p1]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.2.3 SR1: record-name-1 of RELEASE "must be the name
      *> of
      *> a logical record in a sort-merge file description entry and it
      *> may be qualified": SR-REC is written alone and as SR-REC OF
      *> SRT-FILE. SR3: identifier-1 of FROM is a function-identifier
      *> that "must reference an alphanumeric function" (UPPER-CASE),
      *> and record-name-1 and identifier-1 reference different storage
      *> (WS-REC is not the record): the first RELEASE leaves WS-REC
      *> as it was, and the line "WS-REC KEPT" shows it. §1985:XI.4.2.4
      *> GR4: after RELEASE FROM "the information in the area
      *> referenced by identifier-1 is available", as WS-REC is for the
      *> second RELEASE.
      *> §1985:XI.4.3.3 SR2: the file-name of RETURN is described by SD.
      *> SR1: the INTO area WS-OUT is not the record area of SRT-FILE.
      *> §1985:XI.4.3.2 prints AT END and NOT AT END with AT optional:
      *> the second sort writes RETURN ... END and NOT END, RECORD
      *> optional too. §1985:XI.4.3.4 GR2: when no next logical record
      *> exists "the at end condition exists and control is transferred
      *> to imperative-statement-1", GR3: otherwise to
      *> imperative-statement-2 after any implicit move of INTO.
      *> Paths: sort 1 releases two records and returns both then the
      *> at end condition; sort 2 releases none, so its first RETURN
      *> takes the at end path and its NOT END path is not taken; sort 3
      *> sorts an empty USING file into a GIVING file, which holds no
      *> record. Sorted order is §1985:XI.4.4.4 ascending.
      *> The program fixes its collating sequence, ISO-SEQ (STANDARD-1).
      *> The legs fail if a form is refused, the order is wrong, the
      *> at end condition is not raised on an exhausted or empty sort
      *> file, the NOT END branch runs on an empty one, or the GIVING
      *> file of an empty sort holds a record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-RR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT-FILE ASSIGN TO "PB7033RS".
           SELECT EMPTY-FILE ASSIGN TO "PB7033RE".
           SELECT OUT-FILE ASSIGN TO "PB7033RO".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT-FILE.
       01  SR-REC.
           05  SR-KEY PIC X(3).
           05  SR-TAG PIC X(2).
       FD  EMPTY-FILE.
       01  EMPTY-REC PIC X(5).
       FD  OUT-FILE.
       01  OUT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X.
       01  WS-REC PIC X(5).
       01  WS-OUT PIC X(5).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SRT-FILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS IN1-PROC
               OUTPUT PROCEDURE IS OUT1-PROC.
           SORT SRT-FILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS IN2-PROC
               OUTPUT PROCEDURE IS OUT2-PROC.
           OPEN OUTPUT EMPTY-FILE.
           CLOSE EMPTY-FILE.
           SORT SRT-FILE ON ASCENDING KEY SR-KEY
               USING EMPTY-FILE GIVING OUT-FILE.
           OPEN INPUT OUT-FILE.
           READ OUT-FILE
               AT END DISPLAY "SORT 3 GIVING FILE EMPTY"
               NOT AT END DISPLAY "SORT 3 UNEXPECTED " OUT-REC
           END-READ.
           CLOSE OUT-FILE.
           STOP RUN.
       IN1-SEC SECTION.
       IN1-PROC.
           MOVE "bbb22" TO WS-REC.
           RELEASE SR-REC FROM FUNCTION UPPER-CASE (WS-REC).
           DISPLAY "WS-REC KEPT " WS-REC.
           MOVE "AAA11" TO WS-REC.
           RELEASE SR-REC OF SRT-FILE FROM WS-REC.
       OUT1-SEC SECTION.
       OUT1-PROC.
           MOVE "N" TO EOF-FLAG.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRT-FILE RECORD INTO WS-OUT
                   AT END MOVE "Y" TO EOF-FLAG
                       DISPLAY "SORT 1 AT END"
                   NOT AT END DISPLAY "SORT 1 " WS-OUT
               END-RETURN
           END-PERFORM.
       IN2-SEC SECTION.
       IN2-PROC.
           DISPLAY "SORT 2 RELEASES NONE".
       OUT2-SEC SECTION.
       OUT2-PROC.
           RETURN SRT-FILE END
               DISPLAY "SORT 2 AT END"
           NOT END
               DISPLAY "SORT 2 UNEXPECTED " SR-REC
           END-RETURN.
