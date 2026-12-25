      *>--- conformance-case
      *> id: pb881-read-into-constant-record
      *> rules: [SR-13.18.15.3-2, 2014-SR-13.18.15.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb881-read-into-constant-record-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.15.3 SR2: "Neither the data item described by the
      *> subject of the entry nor any data item subordinate to the
      *> subject of the entry shall be specified as a receiving data
      *> item." §2014:13.18.15.2 SR2 says the same.
      *> This leg: the constant record is the receiving item of the
      *> INTO phrase of a READ statement. A compiler that asks in the
      *> MOVE statement only overwrites the constant. (kb/Work PB881)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB881NRI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb881nri.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(5).
       WORKING-STORAGE SECTION.
       01  CA PIC X(5) CONSTANT RECORD VALUE "aaaaa".
       01  WA PIC X(5) VALUE "wwwww".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "fffff" TO FR
           WRITE FR
           CLOSE F
           OPEN INPUT F
<<         READ F INTO CA AT END DISPLAY "END" END-READ
           CLOSE F
           IF CA = "aaaaa" AND WA = "fffff"
               DISPLAY "THE CONSTANT IS UNCHANGED"
           END-IF
           STOP RUN.
