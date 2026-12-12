      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: w85_l1c28_same_sort_merge_area
      *> rules: [1985-FMT-XI.2.5.2]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1c28_same_sort_merge_area, whose rows are the later
      *>   editions' successors of the 1985 rows named in `rules`.
      *>   1985-FMT-XI.2.5.2: the general format of clause
      *>     XI.2.5.2 of the 1985 standard (the row's own id).
      *> ISO §2023:12.4.6.4.3 SR1 / §2023:12.4.6.4.4 GR4 — sort-merge-area SAME
      *> clauses, in both spellings, over sort files and non-sort files.
      *> SR1: "SORT and SORT-MERGE are equivalent."
      *>   cite.py: OK  §2023:12.4.6.4.3 SR1  (Syntax rules)
      *> GR4 a): "Any storage area allocated for the sorting or merging
      *>   of a sort or merge file specified in a sort-merge-area format
      *>   SAME clause is available for reuse in sorting or merging any
      *>   of the other sort or merge files specified in that
      *>   sort-merge-area format SAME clause."
      *>   cite.py: OK  §2023:12.4.6.4.4 GR4a  (General rules)
      *> GR4 b): "Storage areas assigned to files specified in a
      *>   sort-merge-area format SAME clause that do not represent sort
      *>   or merge files may be allocated as needed for sorting or
      *>   merging ..."
      *>   cite.py: OK  §2023:12.4.6.4.4 GR4b  (General rules)
      *> GR4 c): "Storage areas assigned to files specified in a
      *>   sort-merge-area format SAME clause other than sort or merge
      *>   files do not share the same storage area with each other."
      *>   cite.py: OK  §2023:12.4.6.4.4 GR4c  (General rules)
      *> (GR5 is respected: F3/F4 are closed during every SORT.)
      *>   cite.py: OK  §2023:12.4.6.4.4 GR5  (General rules)
      *> Derivation, by output line:
      *>  1 "C F3-ONE F4-ONE": F3 and F4 are both in the SORT clause and
      *>    both open OUTPUT; GR4 c) says their areas are NOT shared,
      *>    so after MOVE F3-ONE / MOVE F4-ONE each area keeps its own
      *>    value (a shared area would show F4-ONE twice).
      *>  2-4 "S1 A".."S1 C": SORT S1 ascending over released C,A,B.
      *>  5-7 "S2 3".."S2 1": SORT S2 descending over released 1,3,2;
      *>    S2 shares S1's sort storage (GR4 a) - reuse is transparent,
      *>    the second sort orders correctly.
      *>  8-10 "S3 X".."S3 Z": S3 is named in a SORT-MERGE clause; by
      *>    SR1 that clause is the same sort-merge-area format, so the
      *>    program is legal and S3 sorts exactly as S1 does.
      *>  11 "R F3-ONE F4-ONE": F3/F4 storage may have been used for the
      *>    sorts (GR4 b); that never alters their FILES, and reading
      *>    both back (both open at once, GR4 c) gives each its own
      *>    record.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C28B85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "L1C28BS1.TMP".
           SELECT S2 ASSIGN TO "L1C28BS2.TMP".
           SELECT S3 ASSIGN TO "L1C28BS3.TMP".
           SELECT F3 ASSIGN TO "L1C28B3.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F4 ASSIGN TO "L1C28B4.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME SORT AREA FOR S1 S2 F3 F4
           SAME SORT-MERGE AREA FOR S3 F3.
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 S1-REC PIC X.
       SD S2.
       01 S2-REC.
          05 S2-K PIC 9.
       SD S3.
       01 S3-REC PIC X.
       FD F3.
       01 F3-REC PIC X(6).
       FD F4.
       01 F4-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC 9.
       01  S2-K-E PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           OPEN OUTPUT F3 F4
           MOVE "F3-ONE" TO F3-REC
           MOVE "F4-ONE" TO F4-REC
           DISPLAY "C " F3-REC " " F4-REC
           WRITE F3-REC
           WRITE F4-REC
           CLOSE F3 F4
           SORT S1 ON ASCENDING KEY S1-REC
               INPUT PROCEDURE IS IN-1
               OUTPUT PROCEDURE IS OUT-1
           SORT S2 ON DESCENDING KEY S2-K
               INPUT PROCEDURE IS IN-2
               OUTPUT PROCEDURE IS OUT-2
           SORT S3 ON ASCENDING KEY S3-REC
               INPUT PROCEDURE IS IN-3
               OUTPUT PROCEDURE IS OUT-3
           OPEN INPUT F3 F4
           READ F3 AT END CONTINUE END-READ
           READ F4 AT END CONTINUE END-READ
           DISPLAY "R " F3-REC " " F4-REC
           CLOSE F3 F4
           EXIT PROGRAM.
       IN-1 SECTION.
       I1-1.
           MOVE "C" TO S1-REC
           RELEASE S1-REC
           MOVE "A" TO S1-REC
           RELEASE S1-REC
           MOVE "B" TO S1-REC
           RELEASE S1-REC.
       OUT-1 SECTION.
       O1-1.
           MOVE 0 TO WS-EOF
           PERFORM UNTIL WS-EOF = 1
               RETURN S1
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "S1 " S1-REC
               END-RETURN
           END-PERFORM.
       IN-2 SECTION.
       I2-1.
           MOVE 1 TO S2-K
           RELEASE S2-REC
           MOVE 3 TO S2-K
           RELEASE S2-REC
           MOVE 2 TO S2-K
           RELEASE S2-REC.
       OUT-2 SECTION.
       O2-1.
           MOVE 0 TO WS-EOF
           PERFORM UNTIL WS-EOF = 1
               RETURN S2
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                   MOVE S2-K TO S2-K-E
                   DISPLAY "S2 " S2-K-E
               END-RETURN
           END-PERFORM.
       IN-3 SECTION.
       I3-1.
           MOVE "Z" TO S3-REC
           RELEASE S3-REC
           MOVE "X" TO S3-REC
           RELEASE S3-REC
           MOVE "Y" TO S3-REC
           RELEASE S3-REC.
       OUT-3 SECTION.
       O3-1.
           MOVE 0 TO WS-EOF
           PERFORM UNTIL WS-EOF = 1
               RETURN S3
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "S3 " S3-REC
               END-RETURN
           END-PERFORM.
       END PROGRAM L1C28B85.
      *>--- test
      *> id: 1985-GR-XI_2_5_4-1
      *> rules: [1985-GR-XI.2.5.4-1]
      *> accept: [85]
      *>---
      *> §1985:XI.2.5.4 GR1 (THE SAME RECORD/SORT/SORT-MERGE AREA
      *> CLAUSE). An output test: the program must translate and run at
      *> 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the confirmation pass's redraft
      *> (WEAK original) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRA85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT-FILE ASSIGN TO SORTWK.
           SELECT FILE-B ASSIGN TO FILEB.
       I-O-CONTROL.
           SAME RECORD AREA FOR SRT-FILE FILE-B.
       DATA DIVISION.
       FILE SECTION.
       SD  SRT-FILE.
       01  SRT-REC.
           05  SRT-KEY PIC X(10).
       FD  FILE-B
           LABEL RECORDS ARE STANDARD.
       01  REC-B PIC X(5).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P1.
           OPEN OUTPUT FILE-B.
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS IN-SEC
               OUTPUT PROCEDURE IS OUT-SEC.
           CLOSE FILE-B.
           EXIT PROGRAM.
       IN-SEC SECTION.
       I1.
           MOVE "ABCDEFGHIJ" TO SRT-REC.
           DISPLAY REC-B.
           MOVE "XY" TO REC-B.
           DISPLAY SRT-REC.
           RELEASE SRT-REC.
           MOVE "MNOPQRSTUV" TO SRT-REC.
           RELEASE SRT-REC.
       OUT-SEC SECTION.
       O1.
           RETURN SRT-FILE AT END GO TO O9.
           DISPLAY REC-B.
           GO TO O1.
       O9.
           EXIT.
       END PROGRAM SRA85.
      *>--- test
      *> id: 1985-GR-XI_2_5_4-2
      *> rules: [1985-GR-XI.2.5.4-2]
      *> portable: unverified
      *>---
      *> §1985:XI.2.5.4 GR2 (THE SAME RECORD/SORT/SORT-MERGE AREA
      *> CLAUSE). A refusal: the rule forbids line 10 of the program
      *> below, and WiseOwl refuses it at 85 with COBOL2738 there; a
      *> compiler that accepts it fails. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SSA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO DISK1.
           SELECT OUT-FILE ASSIGN TO DISK2.
           SELECT SRT-FILE ASSIGN TO DISK3.
       I-O-CONTROL.
           SAME SORT AREA FOR IN-FILE OUT-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE LABEL RECORDS ARE STANDARD.
       01  IN-REC PIC X(10).
       FD  OUT-FILE LABEL RECORDS ARE STANDARD.
       01  OUT-REC PIC X(10).
       SD  SRT-FILE.
       01  SRT-REC PIC X(10).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: g85_f26_03
      *> rules: [1985-GR-XI.2.5.4-2]
      *> accept: [85]
      *>---
      *> §1985:XI.2.5.4 GR2 - "If the SAME SORT AREA or SAME SORT-MERGE
      *>   AREA clause is used, at least one of the file-names must
      *>   represent a sort or merge file." Items a-d: sort storage is
      *>   reused among the named sort files (a), non-sort files' areas
      *>   may serve the sorts (b, extent implementor-defined), "Files
      *>   other than sort or merge files do not share the same storage
      *>   area with each other" (c), and the non-sort files are not
      *>   open during a SORT on a named sort file (d).
      *>   cite.py: OK  §1985:XI.2.5.4 GR2
      *> Both spellings are used, each naming sort files and the
      *> non-sort files F3 and F4; F3/F4 are closed during every SORT
      *> (item d). Derivation, by line:
      *>  1 C F3-ONE F4-ONE - F3 and F4 are both open OUTPUT and both
      *>    named in one SAME SORT AREA clause; by item c their record
      *>    areas are distinct, so each keeps its own MOVE (a shared
      *>    area would print F4-ONE twice).
      *>  2-4 S1 A, S1 B, S1 C - S1 ascending over C,A,B
      *>    (§1985:XI.4.3.4 GR2, cite.py: OK: records returned "as
      *>    determined by the keys listed in the SORT").
      *>  5-7 S2 3, S2 2, S2 1 - S2 descending over 1,3,2; S2 reuses
      *>    S1's sort storage (item a), invisibly.
      *>  8-10 S3 X, S3 Y, S3 Z - S3 named in a SAME SORT-MERGE AREA
      *>    clause sorts likewise.
      *>  11 R F3-ONE F4-ONE - item b may lend F3/F4 storage to the
      *>    sorts, never their files: both read back their own record,
      *>    both open at once (item c).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2603.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "G85F2603.S1".
           SELECT S2 ASSIGN TO "G85F2603.S2".
           SELECT S3 ASSIGN TO "G85F2603.S3".
           SELECT F3 ASSIGN TO "G85F2603.F3"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F4 ASSIGN TO "G85F2603.F4"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME SORT AREA FOR S1 S2 F3 F4
           SAME SORT-MERGE AREA FOR S3 F3.
       DATA DIVISION.
       FILE SECTION.
       SD  S1.
       01  S1-REC PIC X.
       SD  S2.
       01  S2-REC.
           05  S2-K PIC 9.
       SD  S3.
       01  S3-REC PIC X.
       FD  F3.
       01  F3-REC PIC X(6).
       FD  F4.
       01  F4-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC 9.
       01  S2-K-E PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           OPEN OUTPUT F3 F4.
           MOVE "F3-ONE" TO F3-REC.
           MOVE "F4-ONE" TO F4-REC.
           DISPLAY "C " F3-REC " " F4-REC.
           WRITE F3-REC.
           WRITE F4-REC.
           CLOSE F3 F4.
           SORT S1 ON ASCENDING KEY S1-REC
               INPUT PROCEDURE IS IN-1
               OUTPUT PROCEDURE IS OUT-1.
           SORT S2 ON DESCENDING KEY S2-K
               INPUT PROCEDURE IS IN-2
               OUTPUT PROCEDURE IS OUT-2.
           SORT S3 ON ASCENDING KEY S3-REC
               INPUT PROCEDURE IS IN-3
               OUTPUT PROCEDURE IS OUT-3.
           OPEN INPUT F3 F4.
           READ F3 AT END MOVE SPACES TO F3-REC.
           READ F4 AT END MOVE SPACES TO F4-REC.
           DISPLAY "R " F3-REC " " F4-REC.
           CLOSE F3 F4.
           EXIT PROGRAM.
       IN-1 SECTION.
       I1-1.
           MOVE "C" TO S1-REC.
           RELEASE S1-REC.
           MOVE "A" TO S1-REC.
           RELEASE S1-REC.
           MOVE "B" TO S1-REC.
           RELEASE S1-REC.
       OUT-1 SECTION.
       O1-1.
           MOVE 0 TO WS-EOF.
           PERFORM UNTIL WS-EOF = 1
               RETURN S1
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                   DISPLAY "S1 " S1-REC
               END-RETURN
           END-PERFORM.
       IN-2 SECTION.
       I2-1.
           MOVE 1 TO S2-K.
           RELEASE S2-REC.
           MOVE 3 TO S2-K.
           RELEASE S2-REC.
           MOVE 2 TO S2-K.
           RELEASE S2-REC.
       OUT-2 SECTION.
       O2-1.
           MOVE 0 TO WS-EOF.
           PERFORM UNTIL WS-EOF = 1
               RETURN S2
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                   MOVE S2-K TO S2-K-E
                   DISPLAY "S2 " S2-K-E
               END-RETURN
           END-PERFORM.
       IN-3 SECTION.
       I3-1.
           MOVE "Z" TO S3-REC.
           RELEASE S3-REC.
           MOVE "X" TO S3-REC.
           RELEASE S3-REC.
           MOVE "Y" TO S3-REC.
           RELEASE S3-REC.
       OUT-3 SECTION.
       O3-1.
           MOVE 0 TO WS-EOF.
           PERFORM UNTIL WS-EOF = 1
               RETURN S3
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                   DISPLAY "S3 " S3-REC
               END-RETURN
           END-PERFORM.
       END PROGRAM G85F2603.
      *>--- test
      *> id: 1985-SR-XI_2_5_3-5
      *> rules: [1985-SR-XI.2.5.3-5]
      *> portable: unverified
      *>---
      *> §1985:XI.2.5.3 SR5 (THE SAME RECORD/SORT/SORT-MERGE AREA
      *> CLAUSE). A refusal: the rule forbids line 12 of the program
      *> below, and WiseOwl refuses it at 85 with COBOL2738 there; a
      *> compiler that accepts it fails. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SAMESRT.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT SD-A ASSIGN TO SORTWK1.
000700     SELECT SD-B ASSIGN TO SORTWK2.
000800     SELECT SD-C ASSIGN TO SORTWK3.
000900     SELECT SD-D ASSIGN TO SORTWK4.
001000 I-O-CONTROL.
001100     SAME SORT AREA FOR SD-A SD-B
001200     SAME SORT AREA FOR SD-A SD-C.
001300 DATA DIVISION.
001400 FILE SECTION.
001500 SD  SD-A.
001600 01  REC-A PIC X(10).
001700 SD  SD-B.
001800 01  REC-B PIC X(10).
001900 SD  SD-C.
002000 01  REC-C PIC X(10).
002100 SD  SD-D.
002200 01  REC-D PIC X(10).
002300 PROCEDURE DIVISION.
002400 P1.
002500     DISPLAY "OK".
002600     STOP RUN.
      *>--- test
      *> id: pb5389-report-file-same-area-in-sort-area-85
      *> rules: [1985-SR-XI.2.5.3-5]
      *> accept: [85]
      *>---
      *> kb/Work PB5389. The accepted twin of
      *> pb5389-report-file-same-area-omitted-from-sort-area-85: the SAME
      *> SORT AREA clause names every file of the SAME AREA clause that
      *> holds the report file RPF, so §1985:XI.2.5.3 SR5c ("all of the
      *> files named in that SAME clause must be named in that SAME SORT
      *> AREA", cite.py: OK) holds and the program compiles and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5389P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "pb5389r.txt".
           SELECT OF1 ASSIGN TO "pb5389o.dat".
           SELECT SF ASSIGN TO "pb5389s.tmp".
       I-O-CONTROL.
           SAME AREA FOR RPF OF1
           SAME SORT AREA FOR RPF OF1 SF.
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS R1.
       FD OF1.
       01 O1 PIC X(10).
       SD SF.
       01 S1 PIC X(10).
       REPORT SECTION.
       RD R1.
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT RPF.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPF.
           DISPLAY "RAN".
           EXIT PROGRAM.
       END PROGRAM PB5389P.
      *>--- test
      *> id: pb5389-report-file-same-area-omitted-from-sort-area-85
      *> rules: [1985-SR-XI.2.5.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5389. A report file may be named in a SAME clause
      *> without the RECORD phrase (§1985:XIII.2.4.3 SR2, "A file-name
      *> that represents a report file can appear in a MULTIPLE FILE TAPE
      *> clause or in a SAME clause", cite.py: OK), and it is not a sort
      *> or merge file, so §1985:XI.2.5.3 SR5c governs it: "all of the
      *> files named in that SAME clause must be named in that SAME SORT
      *> AREA" clause (cite.py: OK). RPF is in SAME AREA with OF1 and in
      *> SAME SORT AREA without it: refused, citing SR5c. The accepted
      *> twin is pb5389-report-file-same-area-in-sort-area-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5389N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "pb5389r.txt".
           SELECT OF1 ASSIGN TO "pb5389o.dat".
           SELECT SF ASSIGN TO "pb5389s.tmp".
       I-O-CONTROL.
           SAME AREA FOR RPF OF1
           SAME SORT AREA FOR RPF SF.
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS R1.
       FD OF1.
       01 O1 PIC X(10).
       SD SF.
       01 S1 PIC X(10).
       REPORT SECTION.
       RD R1.
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT RPF.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPF.
           DISPLAY "RAN".
           STOP RUN.
