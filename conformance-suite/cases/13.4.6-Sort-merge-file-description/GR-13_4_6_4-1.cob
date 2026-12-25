      *>--- conformance-case
      *> id: GR-13_4_6_4-1
      *> rules: [GR-13.4.6.4-1, GR-9.1.19-p1, SR-9.1.19-p2,
      *>    GR-13.4.6.1-p1, GR-13.4.1-p1, 2014-FMT-13.4.5.1,
      *>    2014-GR-13.4.5.3-1, 2014-GR-9.1.16-p1, 2014-SR-9.1.16-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.4.6.4 GR1 (Sort-merge file description entry). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text,
      *> §2023:13.18.43.4 GR15) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Corrected by hand: Order of alphanumeric keys AAA/BBB rests on
      *> the implementor-defined native collating sequence; use numeric
      *> keys so the order is portable. (§2023:13.18.43.4 GR15)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDBYTES.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE
           RECORD IS VARYING IN SIZE FROM 3 TO 10 CHARACTERS
               DEPENDING ON WS-LEN.
       01  SORT-REC.
           05 S-KEY  PIC 9(3).
           05 S-DATA PIC X(7).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE "222xx" TO SORT-REC
           MOVE 5 TO WS-LEN
           RELEASE SORT-REC
           MOVE "111yyyy" TO SORT-REC
           MOVE 7 TO WS-LEN
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE WS-LEN TO WS-LEN-E
                       DISPLAY WS-LEN-E
                       DISPLAY SORT-REC(1:WS-LEN)
               END-RETURN
           END-PERFORM.
