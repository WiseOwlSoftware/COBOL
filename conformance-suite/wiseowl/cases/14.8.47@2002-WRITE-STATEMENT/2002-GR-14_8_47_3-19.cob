      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-19
      *> rules: [GR-14.9.51.4-20, 2002-GR-14.8.47.3-19, 2002-GR-9.1.12.5-3,
      *>    2014-GR-9.1.12.5-3, GR-9.1.13.6-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR19: "When an attempt is made to write beyond
      *> the externally-defined boundaries of the physical file, the
      *> execution of the WRITE statement is unsuccessful and the I-O
      *> status value of the write file connector is set to '34'."
      *> §2002:9.1.12.5 GR3: "The implementor specifies the manner in
      *> which these boundaries are defined" (§2014:9.1.12.5
      *> GR3 and §2023:9.1.13.6 GR3 likewise). WiseOwl COBOL's
      *> determination (docs/CONFORMANCE.md 2002-DOC-B.1-84): the
      *> boundary is the capacity of the medium, so no number of
      *> records is a boundary of its own. The test
      *> AWriteBeyondTheBoundary_SetsTheBoundaryStatus_RunsTheUseDeclarative_AndLeavesTheRecordAreaAlone
      *> sets a medium that is full and reads 34. Here two records are
      *> written below the boundary with status 00 and read back. The
      *> rows are ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
      *> §2023:14.9.51.4 GR20 is the same rule, and §2023:9.1.13.6 GR3
      *> leaves the boundaries to the implementor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRT34.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "WRT34DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       01  WS-CNT  PIC 9 VALUE 0.
       01  WS-CNT-E PIC Z9.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           DISPLAY "OPEN " WS-STAT
           MOVE "RECORD-ONE" TO OUT-REC
           WRITE OUT-REC
           DISPLAY "WRITE1 " WS-STAT
           MOVE "RECORD-TWO" TO OUT-REC
           WRITE OUT-REC
           DISPLAY "WRITE2 " WS-STAT
           CLOSE OUT-FILE
           DISPLAY "CLOSE " WS-STAT
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END ADD 1 TO WS-CNT
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "COUNT " WS-CNT-E
           STOP RUN.
