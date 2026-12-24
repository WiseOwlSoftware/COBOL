      *>--- conformance-case
      *> id: SR-13_4_6_3-3
      *> rules: [SR-13.4.6.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.4.6.3 SR3: file-name-1 of an SD shall not be in an
      *> input-output statement. SORT and RETURN are none, so the file
      *> is used through them, with RELEASE of its record.
      *> pb140-close-sd, pb5579-write-file-sort-merge-file and
      *> pb5579-rewrite-file-sort-merge-file have the refusals.
      *> Fails if SORT or RETURN is refused as an input-output
      *> statement, or if the records do not come back by the key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTDEMO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC 9(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE "333" TO SORT-REC
           RELEASE SORT-REC
           MOVE "111" TO SORT-REC
           RELEASE SORT-REC
           MOVE "222" TO SORT-REC
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY SORT-REC
               END-RETURN
           END-PERFORM.
