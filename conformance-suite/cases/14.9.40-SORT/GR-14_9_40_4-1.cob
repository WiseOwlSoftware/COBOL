      *>--- conformance-case
      *> id: GR-14_9_40_4-1
      *> rules: [GR-14.9.40.4-1, 2014-GR-14.9.36.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.4 GR1 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 S-K1 PIC 9.
           05 S-K2 PIC X.
       WORKING-STORAGE SECTION.
       01  WS-DATA VALUE "1B2A1A2B".
           05 WS-ENT PIC X(2) OCCURS 4 TIMES.
       01  I PIC 9.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY S-K1 S-K2
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               MOVE WS-ENT (I) TO SORT-REC
               RELEASE SORT-REC
           END-PERFORM.
       OUT-PROC.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY SORT-REC
               END-RETURN
           END-PERFORM.
