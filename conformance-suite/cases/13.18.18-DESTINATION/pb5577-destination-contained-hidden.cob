      *>--- conformance-case
      *> id: pb5577-destination-contained-hidden
      *> rules: [GR-13.18.18.4-6, GR-13.18.27.4-2, GR-8.4.6.2.1-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The container's A names its own GLOBAL B in its DESTINATION
      *> clause; the contained program validates R and declares a B of
      *> its own. The clause is written in the container, so its B is
      *> the container's (ISO §2023:8.4.6.2.1 GR3a reads a reference in
      *> the element that writes it); the contained program's B, which
      *> would hide the container's in a reference written there, is not
      *> the receiver. A (7) is valid, so 7 moves to the container's B
      *> (§2023:13.18.18.4 GR6) and the contained program's B keeps 5
      *> (kb/Work PB5577 review R2-1: the clause was refused, COBOL7363).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577HO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC 9 DESTINATION B.
       01 B PIC 9 VALUE 0 GLOBAL.
       01  B-E PIC X.
       PROCEDURE DIVISION.
           CALL "PB5577HI"
           MOVE B TO B-E
           DISPLAY "OUTER B=" B-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577HI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9 VALUE 5.
       01  B-E PIC X.
       PROCEDURE DIVISION.
           MOVE 7 TO A
           VALIDATE R
           MOVE B TO B-E
           DISPLAY "INNER B=" B-E
           GOBACK.
       END PROGRAM PB5577HI.
       END PROGRAM PB5577HO.
