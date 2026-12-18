      *>--- conformance-case
      *> id: 2002-GR-14_5_6-5
      *> rules: [2002-GR-14.5.6-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.6 GR5 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS LOC-ALPHA.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR ALPHANUMERIC IS LOCALE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SR-KEY  PIC X(2).
       WORKING-STORAGE SECTION.
       01  WS-EOF   PIC X VALUE "N".
       01  WS-FIRST PIC X VALUE "Y".
       01  WS-OK    PIC X VALUE "Y".
       01  WS-PREV  PIC X(2).
       01  WS-CNT   PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               COLLATING SEQUENCE IS LOC-ALPHA
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           IF WS-OK = "Y"
               DISPLAY "ORDERED"
           ELSE
               DISPLAY "NOT ORDERED"
           END-IF
           DISPLAY "COUNT " WS-CNT
           STOP RUN.
       IN-PROC.
           MOVE "bB" TO SORT-REC
           RELEASE SORT-REC
           MOVE "Aa" TO SORT-REC
           RELEASE SORT-REC
           MOVE "zz" TO SORT-REC
           RELEASE SORT-REC
           MOVE "aA" TO SORT-REC
           RELEASE SORT-REC
           MOVE "B1" TO SORT-REC
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-CNT
                       IF WS-FIRST = "N"
                           IF SR-KEY < WS-PREV
                               MOVE "N" TO WS-OK
                           END-IF
                       END-IF
                       MOVE "N" TO WS-FIRST
                       MOVE SR-KEY TO WS-PREV
               END-RETURN
           END-PERFORM.
