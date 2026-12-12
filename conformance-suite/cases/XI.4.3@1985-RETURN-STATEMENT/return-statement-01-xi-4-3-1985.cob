      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XI_4_3_2
      *> rules: [1985-FMT-XI.4.3.2]
      *> accept: [85]
      *>---
      *> §1985:XI.4.3.2 (THE RETURN STATEMENT). An output test: the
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
       01  WS-REC PIC X.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "DONE".
           EXIT PROGRAM.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "C" TO SORT-KEY.
           RELEASE SORT-REC.
           MOVE "A" TO SORT-KEY.
           RELEASE SORT-REC.
           MOVE "B" TO SORT-KEY.
           RELEASE SORT-REC.
       OUT-PROC SECTION.
       OUT-PARA.
           RETURN SORT-FILE RECORD INTO WS-REC
               AT END MOVE "Y" TO WS-EOF
               NOT AT END DISPLAY WS-REC
           END-RETURN.
           IF WS-EOF = "N" GO TO OUT-PARA.
       OUT-EXIT.
           EXIT.
       END PROGRAM RETTEST.
      *>--- test
      *> id: g85_f27_03
      *> rules: [1985-GR-XI.4.3.4-1]
      *> accept: [85]
      *>---
      *> §1985:XI.4.3.4 GR1 - the two record descriptions of the sort
      *> file share one storage area, an implicit redefinition: each
      *> record is RELEASEd through SR-A (alphanumeric, 6 positions)
      *> and, after each RETURN, read through SR-B (a 2-character key
      *> and a 4-digit unsigned number over the same 6 positions).
      *> Both descriptions are 6 positions long, so no item lies beyond
      *> the current record and nothing undefined is displayed. Fails if
      *> SR-B does not see the bytes RETURN placed in the area (the
      *> SB-K and SB-N columns) or if SB-N is not that numeric view
      *> (the last column, SB-N + 1).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2703.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "g85f2703s.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR-A          PIC X(6).
       01  SR-B.
           05  SB-K      PIC X(2).
           05  SB-N      PIC 9(4).
       WORKING-STORAGE SECTION.
       01  EOF-SW        PIC X VALUE "N".
       01  PLUS1         PIC 9(4).
       01  SB-N-E PIC ZZZ9.
       01  PLUS1-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SF ON ASCENDING KEY SB-K
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           EXIT PROGRAM.
       IN-P.
           MOVE "QQ0041" TO SR-A.
           RELEASE SR-A.
           MOVE "PP1234" TO SR-A.
           RELEASE SR-A.
       OUT-P.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SF
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END
                       COMPUTE PLUS1 = SB-N + 1
                       MOVE SB-N TO SB-N-E
                       MOVE PLUS1 TO PLUS1-E
                       DISPLAY SR-A " " SB-K " " SB-N-E " " PLUS1-E
               END-RETURN
           END-PERFORM.
       END PROGRAM G85F2703.
