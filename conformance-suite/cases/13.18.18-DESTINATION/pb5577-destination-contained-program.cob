      *>--- conformance-case
      *> id: pb5577-destination-contained-program
      *> rules: [GR-13.18.18.4-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A contained program may validate its container's GLOBAL record
      *> (ISO §2023:13.18.27.4 GR2), and the stage two of its elements is
      *> the DESTINATION clause the container's entry wrote: A's content
      *> is moved to the container's B (§2023:13.18.18.4 GR2; kb/Work
      *> PB5577 review R1-1's sibling: the clause was not found and the
      *> move silently omitted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC 9 DESTINATION B.
       01 B PIC 9 VALUE 0 GLOBAL.
       01  B-E PIC X.
       PROCEDURE DIVISION.
           CALL "PB5577CI"
           MOVE B TO B-E
           DISPLAY "OUTER B=" B-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CI.
       PROCEDURE DIVISION.
           MOVE 7 TO A
           VALIDATE R
           GOBACK.
       END PROGRAM PB5577CI.
       END PROGRAM PB5577CO.
