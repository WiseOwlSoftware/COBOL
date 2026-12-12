      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XI_4_3_4-2
      *> rules: [1985-GR-XI.4.3.4-2]
      *> accept: [85]
      *>---
      *> §1985:XI.4.3.4 GR2 (THE RETURN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05  SORT-KEY PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "DONE".
           EXIT PROGRAM.
       IN-PROC.
           MOVE "C" TO SORT-KEY.
           RELEASE SORT-REC.
           MOVE "A" TO SORT-KEY.
           RELEASE SORT-REC.
           MOVE "B" TO SORT-KEY.
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SORT-FILE
                   AT END
                       MOVE "Y" TO EOF-FLAG
                       DISPLAY "AT END"
                   NOT AT END
                       DISPLAY SORT-KEY
               END-RETURN
           END-PERFORM.
       END PROGRAM RETTEST.
      *>--- test
      *> id: g85_bf33_03
      *> rules: [1985-GR-XI.4.3.4-3]
      *> accept: [85]
      *>---
      *> §1985:XI.4.3.4 GR3 - when no at end condition occurs, the
      *> record is made available and the INTO move is executed BEFORE
      *> control goes to imperative-statement-2 (leg A: the NOT AT END
      *> phrase already sees "A1" in both the receiver, which held "..",
      *> and the record area, §1985:XI.4.3.4 GR6); with no NOT AT END
      *> phrase control goes to the end of the RETURN statement (leg B:
      *> the AT END imperative does not run and the next statement sees
      *> "B2" moved INTO the receiver). Leg C is the at end control
      *> (§1985:XI.4.3.4 GR2): its NOT AT END phrase is ignored. A leg
      *> fails if the move follows imperative-statement-2 (A shows
      *> ".."), if the AT END imperative runs on success (A-ATEND or
      *> B-ATEND), or if control does not reach the end of RETURN.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3303.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "bf3303s.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC.
           05  SRT-K PIC X.
           05  SRT-T PIC X.
       WORKING-STORAGE SECTION.
       01  W-X PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRT ON ASCENDING KEY SRT-K
               INPUT PROCEDURE IS REL-P
               OUTPUT PROCEDURE IS RET-P.
           DISPLAY "DONE".
           EXIT PROGRAM.
       REL-P.
           MOVE "B2" TO SRT-REC.
           RELEASE SRT-REC.
           MOVE "A1" TO SRT-REC.
           RELEASE SRT-REC.
       RET-P.
           MOVE ".." TO W-X.
           RETURN SRT INTO W-X
               AT END DISPLAY "A-ATEND"
               NOT AT END DISPLAY "A-NAE[" W-X "][" SRT-REC "]"
           END-RETURN.
           DISPLAY "A-END".
           MOVE ".." TO W-X.
           RETURN SRT INTO W-X
               AT END DISPLAY "B-ATEND"
           END-RETURN.
           DISPLAY "B-END[" W-X "]".
           RETURN SRT
               AT END DISPLAY "C-ATEND"
               NOT AT END DISPLAY "C-NAE"
           END-RETURN.
           DISPLAY "C-END".
       END PROGRAM G85BF3303.
