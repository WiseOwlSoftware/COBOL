      *>--- conformance-case
      *> id: pb347-write-record-of-no-file-control
      *> rules: [SR-14.9.51.3-5, 2014-SR-14.9.47.2-5,
      *>    2002-SR-14.8.47.2-5, 1985-SR-VII.4.7.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.3 SR5 (§2014:14.9.47.2 SR5 and §2002:14.8.47.2
      *> SR5 the same; §1985:VII.4.7.3 SR2 likewise): "Record-name-1 is
      *> the name of a logical record in the file section of the data
      *> division and may be qualified." The control of
      *> pb347-write-record-of-no-file: the WRITE statement names the
      *> record of the file, and that record is read back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB347N7K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IOF ASSIGN TO "pb347n7k.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IOF.
       01  IO-REC.
           05  IR-KEY   PIC X(3).
           05  IR-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WR-KEY   PIC X(3).
           05  WR-DATA  PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IOF.
           MOVE "AAAaaaaa" TO WS-REC.
           MOVE "BBBbbbbb" TO IO-REC.
           WRITE IO-REC.
           CLOSE IOF.
           OPEN INPUT IOF.
           READ IOF AT END DISPLAY "NO RECORD".
           DISPLAY IO-REC.
           CLOSE IOF.
           STOP RUN.
