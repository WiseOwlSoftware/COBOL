      *>--- conformance-case
      *> id: GR-12_4_5_7_4-4
      *> rules: [GR-12.4.5.7.4-4, GR-8.3.2.2.9-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.7.4 GR4 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text,
      *> §2023:12.4.5.7.4 GR4) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "M" "D" "C" "B" "A"
           ALPHABET NAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXCOLL"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               ALTERNATE RECORD KEY IS IDX-ALT WITH DUPLICATES
               FILE STATUS IS WS-FS.
           SELECT SF ASSIGN TO "IDXSORT".
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(3).
           05 IDX-ALT  PIC X(3).
       SD  SF.
       01  SR PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       01  KEYS-IN.
           05 K-IN PIC X(3) OCCURS 3 TIMES.
       01  FILE-ORDER PIC X(9).
       01  SORT-ORDER PIC X(9).
       01  I PIC 9.
       01  P PIC 99.
       01  WHICH-KEY PIC X VALUE "P".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "CAT" TO IDX-KEY
           MOVE "ZED" TO IDX-ALT
           WRITE IDX-REC
           MOVE "ANT" TO IDX-KEY
           MOVE "MOO" TO IDX-ALT
           WRITE IDX-REC
           MOVE "BEE" TO IDX-KEY
           MOVE "DOG" TO IDX-ALT
           WRITE IDX-REC
           CLOSE IDX-FILE
      * Prime record key: file order against a NATIVE sort.
           MOVE "CAT" TO K-IN (1)
           MOVE "ANT" TO K-IN (2)
           MOVE "BEE" TO K-IN (3)
           PERFORM NATIVE-SORT
           OPEN INPUT IDX-FILE
           PERFORM READ-THREE
           IF FILE-ORDER = SORT-ORDER
               DISPLAY "PRIME KEY NATIVE"
           ELSE
               DISPLAY "PRIME KEY OTHER"
           END-IF
      * Alternate record key: start at the native lowest value.
           MOVE "ZED" TO K-IN (1)
           MOVE "MOO" TO K-IN (2)
           MOVE "DOG" TO K-IN (3)
           PERFORM NATIVE-SORT
           MOVE SORT-ORDER (1:3) TO IDX-ALT
           MOVE "A" TO WHICH-KEY
           START IDX-FILE KEY IS NOT LESS THAN IDX-ALT
           PERFORM READ-THREE
           IF FILE-ORDER = SORT-ORDER
               DISPLAY "ALTERNATE KEY NATIVE"
           ELSE
               DISPLAY "ALTERNATE KEY OTHER"
           END-IF
           CLOSE IDX-FILE
           STOP RUN.
       READ-THREE.
           MOVE SPACES TO FILE-ORDER
           MOVE 1 TO P
           PERFORM 3 TIMES
               READ IDX-FILE NEXT RECORD
                   AT END
                       CONTINUE
                   NOT AT END
                       IF WHICH-KEY = "P"
                           MOVE IDX-KEY TO FILE-ORDER (P:3)
                       ELSE
                           MOVE IDX-ALT TO FILE-ORDER (P:3)
                       END-IF
                       ADD 3 TO P
               END-READ
           END-PERFORM.
       NATIVE-SORT.
           SORT SF ON ASCENDING KEY SR
               COLLATING SEQUENCE IS NAT
               INPUT PROCEDURE IS P-IN
               OUTPUT PROCEDURE IS P-OUT.
       P-IN.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               RELEASE SR FROM K-IN (I)
           END-PERFORM.
       P-OUT.
           MOVE SPACES TO SORT-ORDER
           MOVE 1 TO P
           PERFORM 3 TIMES
               RETURN SF
                   AT END
                       CONTINUE
                   NOT AT END
                       MOVE SR TO SORT-ORDER (P:3)
                       ADD 3 TO P
               END-RETURN
           END-PERFORM.
