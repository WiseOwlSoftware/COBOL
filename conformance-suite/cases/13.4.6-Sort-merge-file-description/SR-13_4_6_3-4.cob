      *>--- conformance-case
      *> id: SR-13_4_6_3-4
      *> rules: [SR-13.4.6.3-4, 2014-SR-13.4.5.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.4.6.3 SR4 (Sort-merge file description entry). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text, §2023:14.9.40.4
      *> GR8a) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
           SELECT OUT-FILE ASSIGN TO "SRTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-FILE.
       01 OUT-REC PIC X(3).
       SD SORT-FILE.
       01 SORT-REC.
          05 SORT-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-IN PIC X(3).
       01 WS-OUT PIC X(3).
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           MOVE "N" TO WS-EOF
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE INTO WS-OUT
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY WS-OUT
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           STOP RUN.
       IN-PROC.
           MOVE "CCC" TO WS-IN
           RELEASE SORT-REC FROM WS-IN
           MOVE "AAA" TO WS-IN
           RELEASE SORT-REC FROM WS-IN
           MOVE "BBB" TO WS-IN
           RELEASE SORT-REC FROM WS-IN.
       OUT-PROC.
           OPEN OUTPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END WRITE OUT-REC FROM SORT-REC
               END-RETURN
           END-PERFORM
           CLOSE OUT-FILE.
