      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XI_4_2_2
      *> rules: [1985-FMT-XI.4.2.2]
      *> accept: [85]
      *>---
      *> §1985:XI.4.2.2 (THE RELEASE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT-FILE ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  SRT-FILE.
       01  SRT-REC.
           05  SRT-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(3).
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           EXIT PROGRAM.
       IN-PROC.
           MOVE "BBB" TO WS-REC.
           RELEASE SRT-REC FROM WS-REC.
           MOVE "AAA" TO WS-REC.
           RELEASE SRT-REC FROM WS-REC.
       OUT-PROC.
           RETURN SRT-FILE AT END MOVE "Y" TO WS-EOF.
           DISPLAY SRT-KEY.
           RETURN SRT-FILE AT END MOVE "Y" TO WS-EOF.
           DISPLAY SRT-KEY.
       END PROGRAM RELTST.
      *>--- test
      *> id: g85_f27_02
      *> rules: [1985-GR-XI.4.2.4-1]
      *> accept: [85]
      *>---
      *> §1985:XI.4.2.4 GR1 - each RELEASE releases the record named by
      *> record-name-1 to the initial phase of the sort: the input
      *> procedure builds four records in the sort record area but
      *> RELEASEs only three (the "X" record is built and overwritten
      *> before any RELEASE). The output procedure RETURNs what was
      *> sorted. Fails if a released record is missing, if the
      *> unreleased record appears, or if the content released is not
      *> the record area's content at that RELEASE (COUNT 3 and the
      *> three record lines).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2702.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "g85f2702s.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SF-REC.
           05  SF-KEY    PIC X.
           05  SF-DATA   PIC X(3).
       WORKING-STORAGE SECTION.
       01  EOF-SW        PIC X VALUE "N".
       01  REC-COUNT     PIC 9 VALUE 0.
       01  REC-COUNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SF ON ASCENDING KEY SF-KEY
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           MOVE REC-COUNT TO REC-COUNT-E
           DISPLAY "COUNT " REC-COUNT-E.
           EXIT PROGRAM.
       IN-P.
           DISPLAY "INPUT".
           MOVE "C" TO SF-KEY.
           MOVE "CCC" TO SF-DATA.
           RELEASE SF-REC.
           MOVE "X" TO SF-KEY.
           MOVE "XXX" TO SF-DATA.
           MOVE "A" TO SF-KEY.
           MOVE "AAA" TO SF-DATA.
           RELEASE SF-REC.
           MOVE "B" TO SF-KEY.
           MOVE "BBB" TO SF-DATA.
           RELEASE SF-REC.
       OUT-P.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SF
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END
                       ADD 1 TO REC-COUNT
                       DISPLAY SF-REC
               END-RETURN
           END-PERFORM.
       END PROGRAM G85F2702.
      *>--- test
      *> id: w85_l1_release_same_record_area
      *> rules: [1985-GR-XI.4.2.4-2]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1_release_same_record_area, whose rows are the later
      *>   editions' successors of the 1985 rows named in `rules`.
      *>   §1985:XI.4.2.4 GR2 "The logical record released by the
      *>     execution of the RELEASE statement is no longer"
      *> ISO §2023:14.9.32.4 GR3 — RELEASE under SAME RECORD AREA: the released logical record STAYS
      *> available in the record area (the "unless … SAME RECORD AREA clause" branch of sentence 1)
      *> and is ALSO available as a record of the other file named in that clause (sentence 2).
      *> DERIVATION — every expected line follows from the rule text, nothing from the compiler.
      *>  · §2023:12.4.6.4.4 GR2: a record-area format SAME clause makes the listed files "share a
      *>    memory area for processing the current logical record … equivalent to an implicit
      *>    redefinition of the area with records aligned on the leftmost byte position", and the
      *>    area is available "when any file connector referenced by file-name-1, file-name-2, …
      *>    is open" — hence OUTF is opened before the SORT and stays open across both phases.
      *>  · §2023:14.9.32.4 GR3 sentence 1: because SRTF is named in a SAME RECORD AREA clause, the
      *>    release does NOT withdraw the record — SRT-REC still reads the eight bytes released
      *>    (R1-SRT / R2-SRT).
      *>  · §2023:14.9.32.4 GR3 sentence 2: the same logical record is available as a record of the
      *>    other file referenced in that clause — OUT-REC reads the identical eight bytes
      *>    (R1-OUT / R2-OUT), leftmost-aligned, so OUT-KEY/OUT-TXT overlay SRT-KEY/SRT-TXT.
      *>  · §2023:14.9.32.4 GR2 + §2023:14.9.40.4 GR8a + §2023:14.9.34.4 GR3: the records really were released
      *>    to the sort, so the output procedure returns them by ASCENDING SRT-KEY — "the record
      *>    containing the key data item with the lower value is returned first" — AAA then BBB.
      *>    Without this leg a compiler that made RELEASE a no-op would still pass the two
      *>    availability checks above.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RSR0185.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "l1rsr01-sort.dat".
           SELECT OUTF ASSIGN TO "l1rsr01-out.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR SRTF OUTF.
       DATA DIVISION.
       FILE SECTION.
       SD SRTF.
       01 SRT-REC.
          05 SRT-KEY PIC X(3).
          05 SRT-TXT PIC X(5).
       FD OUTF.
       01 OUT-REC.
          05 OUT-KEY PIC X(3).
          05 OUT-TXT PIC X(5).
       WORKING-STORAGE SECTION.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
      *> OUTF open => the shared record area is available to the runtime element (12.4.6.4.4 GR2).
           OPEN OUTPUT OUTF
           SORT SRTF ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           CLOSE OUTF
           DISPLAY "DONE"
           EXIT PROGRAM.
       FEED.
           MOVE "BBB" TO SRT-KEY
           MOVE "bbbbb" TO SRT-TXT
           RELEASE SRT-REC
           DISPLAY "R1-SRT=[" SRT-REC "]"
           DISPLAY "R1-OUT=[" OUT-REC "]"
           MOVE "AAA" TO SRT-KEY
           MOVE "aaaaa" TO SRT-TXT
           RELEASE SRT-REC
           DISPLAY "R2-SRT=[" SRT-REC "]"
           DISPLAY "R2-OUT=[" OUT-REC "]".
       DRAIN.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRTF RECORD
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       DISPLAY "SORTED=[" SRT-REC "]"
                       WRITE OUT-REC
               END-RETURN
           END-PERFORM.
       END PROGRAM L1RSR0185.
