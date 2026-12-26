      *>--- conformance-case
      *> id: GR-14_6_3-2
      *> rules: [GR-14.6.3-2, GR-14.6.3-p3, GR-A.2-11,
      *>    2014-GR-14.6.3-p3, 2014-GR-14.6.3-2, GR-14.6.3-p9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.6.3 GR2 (Execution). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Fails if a procedure is not executed: its line is missing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTPROC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
           SELECT IN-1 ASSIGN TO "SPIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-2 ASSIGN TO "SPIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC X(3).
       FD  IN-1.
       01  IN-1-REC PIC X(3).
       FD  IN-2.
       01  IN-2-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE SORT"
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               COLLATING SEQUENCE IS ISO-SEQ
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           DISPLAY "AFTER SORT"
           OPEN OUTPUT IN-1 IN-2
           MOVE "DDD" TO IN-1-REC
           WRITE IN-1-REC
           MOVE "EEE" TO IN-2-REC
           WRITE IN-2-REC
           CLOSE IN-1 IN-2
           MOVE "N" TO WS-EOF
           DISPLAY "BEFORE MERGE"
           MERGE SORT-FILE ON ASCENDING KEY SORT-KEY
               COLLATING SEQUENCE IS ISO-SEQ
               USING IN-1 IN-2
               OUTPUT PROCEDURE IS OUT-PROC
           DISPLAY "AFTER MERGE"
           STOP RUN.
       IN-PROC.
           DISPLAY "IN INPUT PROCEDURE"
           MOVE "CCC" TO SORT-REC
           RELEASE SORT-REC
           MOVE "AAA" TO SORT-REC
           RELEASE SORT-REC
           MOVE "BBB" TO SORT-REC
           RELEASE SORT-REC.
       OUT-PROC.
           DISPLAY "IN OUTPUT PROCEDURE"
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SORT-KEY
               END-RETURN
           END-PERFORM.
