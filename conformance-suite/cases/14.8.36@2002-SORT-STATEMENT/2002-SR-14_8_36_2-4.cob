      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-4
      *> rules: [2002-SR-14.8.36.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR4 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> SORT-FILE is described by an SD, the sort-merge file
      *> description entry SR4 requires; the test breaks portability by
      *> DISPLAYing SR-KEY, an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTSD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SR-KEY  PIC 9.
           05 SR-NAME PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-KEY-ED PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE 3 TO SR-KEY
           MOVE "CHARL" TO SR-NAME
           RELEASE SORT-REC
           MOVE 1 TO SR-KEY
           MOVE "ALPHA" TO SR-NAME
           RELEASE SORT-REC
           MOVE 2 TO SR-KEY
           MOVE "BRAVO" TO SR-NAME
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE SR-KEY TO WS-KEY-ED
                       DISPLAY WS-KEY-ED " " SR-NAME
               END-RETURN
           END-PERFORM.
