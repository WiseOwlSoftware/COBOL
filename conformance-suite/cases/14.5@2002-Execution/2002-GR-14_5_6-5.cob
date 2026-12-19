      *>--- conformance-case
      *> id: 2002-GR-14_5_6-5
      *> rules: [2002-GR-14.5.6-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.6 GR5 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: SORT
      *> naming an alphabet associated with a locale uses "category
      *> LC_COLLATE in the associated locale"; the relation check uses
      *> the same LOC-ALPHA via PROGRAM COLLATING SEQUENCE; what the
      *> text leaves to the implementor, which this test does not show:
      *> 14.5.6 GR1: "the user default locale becomes the current
      *> locale". ALPHABET IS LOCALE names no locale, so the LC_COLLATE
      *> ordering of bB/Aa/zz/aA/B1 is the environment's and not
      *> portable. Only consistency with the same alphabet and the
      *> record count are portable; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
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
       01  WS-PREV  PIC X(2) VALUE SPACES.
       01  WS-CNT   PIC 9 VALUE 0.
       01  WS-CNT-E PIC Z.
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
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "COUNT " WS-CNT-E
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
