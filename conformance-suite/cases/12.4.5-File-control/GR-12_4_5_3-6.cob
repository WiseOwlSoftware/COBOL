      *>--- conformance-case
      *> id: GR-12_4_5_3-6
      *> rules: [GR-12.4.5.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.3 GR6 (File control entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:12.4.5.3 GR6a) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLIDX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "3" "2" "1"
           ALPHABET NAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXCOLL"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY.
           SELECT SF ASSIGN TO "IDXSORT".
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(3).
       SD  SF.
       01  SR PIC X(3).
       WORKING-STORAGE SECTION.
       01  KEYS-IN.
           05 K-IN PIC X(3) OCCURS 3 TIMES.
       01  FILE-ORDER PIC X(9) VALUE SPACES.
       01  SORT-ORDER PIC X(9) VALUE SPACES.
       01  I PIC 9.
       01  P PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "003" TO K-IN (1)
           MOVE "001" TO K-IN (2)
           MOVE "002" TO K-IN (3)
           OPEN OUTPUT IDX-FILE
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               MOVE K-IN (I) TO IDX-KEY
               WRITE IDX-REC
           END-PERFORM
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE 1 TO P
           PERFORM 3 TIMES
               READ IDX-FILE NEXT RECORD
                   AT END
                       CONTINUE
                   NOT AT END
                       MOVE IDX-KEY TO FILE-ORDER (P:3)
                       ADD 3 TO P
               END-READ
           END-PERFORM
           CLOSE IDX-FILE
           SORT SF ON ASCENDING KEY SR
               COLLATING SEQUENCE IS NAT
               INPUT PROCEDURE IS P-IN
               OUTPUT PROCEDURE IS P-OUT
           IF FILE-ORDER = SORT-ORDER
               DISPLAY "KEYS IN NATIVE ORDER"
           ELSE
               DISPLAY "KEYS IN OTHER ORDER"
           END-IF
           STOP RUN.
       P-IN.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               RELEASE SR FROM K-IN (I)
           END-PERFORM.
       P-OUT.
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
