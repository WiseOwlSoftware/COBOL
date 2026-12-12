      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1087-same-one-file
      *> rules: [FMT-12.4.6.4.2]
      *> portable: unverified
      *>---
      *> kb/Work PB1087 - a record-area SAME clause naming ONE file; the format prints file-name-1 { file-name-2 } ... so a second file is required.
      *>   cite.py --check 12.4.6.4.4 "A record-area format SAME clause specifies that two or more files referenced by file-name-1, file-name-2" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N0.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N01.dat".
           SELECT F2 ASSIGN TO "PB1087N02.dat".
           SELECT F3 ASSIGN TO "PB1087N03.dat".
           SELECT S1 ASSIGN TO "PB1087N0s.dat".
           SELECT R1 ASSIGN TO "PB1087N0r.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: pb6074_same_record_area_redefines_in_second_record
      *> rules: [GR-12.4.6.4.4-2, GR-13.18.44.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB6074 item 3 (PB5729): a REDEFINES written INSIDE the record of the second file of a SAME RECORD AREA group.
      *>   §2023:12.4.6.4.4 GR2 (cite.py: OK on its quoted sentence "A logical record in the shared memory area is a logical record
      *>   of each file open in the output mode") makes B-REC and A-REC one memory area, so B-N, which redefines B-X, is a window over
      *>   the same bytes as B-X, and both are windows over A-REC (§2023:13.18.44.4 GR1: the redefinition "starts at the first bit of
      *>   the data item referenced by data-name-2"). The compiler classes the redefinition B-N / B-X as one area and the implicit
      *>   redefinition B-REC / A-REC as another that holds the first; it must make ONE overlay of them and assign each name its
      *>   window. Values (each derived from the layout: B-X is A-REC positions 1-4, B-Y positions 5-6):
      *>   A-REC = 123456 gives B-X 1234, B-N 1234, B-Y 56; then B-N = 9876 gives A-REC 987656.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6074R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "pb6074r-a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FB ASSIGN TO "pb6074r-b.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR FA FB.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 A-REC PIC X(6).
       FD FB.
       01 B-REC.
          05 B-X PIC X(4).
          05 B-N REDEFINES B-X PIC 9(4).
          05 B-Y PIC X(2).
       WORKING-STORAGE SECTION.
       01  B-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT FA.
           MOVE "123456" TO A-REC.
           MOVE B-N TO B-N-E
           DISPLAY "X[" B-X "] N[" B-N-E "] Y[" B-Y "]".
           MOVE 9876 TO B-N.
           DISPLAY "A[" A-REC "]".
           CLOSE FA.
           EXIT PROGRAM.
       END PROGRAM PB6074R.
      *>--- test
      *> id: pb235_same_record_area_close
      *> rules: [GR-12.4.6.4.4-2, GR-14.9.6.4-7, DOC-A.1-24]
      *> accept: [85, 2002]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB235SRA.
      *> kb/Work PB235 - ISO 14.9.6.4 GR7, the availability of the record
      *> area after a CLOSE, over a SAME RECORD AREA group. Every value
      *> below is DERIVED from the rule, not observed:
      *>
      *> GR7: "If file-name-1 is specified in a SAME RECORD AREA clause,
      *> the record area is available to the runtime element if any of the
      *> file connectors referenced by the other file-names in that SAME
      *> RECORD AREA clause are open." 12.4.6.4.4 GR2 says the same thing
      *> from the clause's side and adds which record it holds: "A logical
      *> record in the shared memory area is a logical record of each file
      *> open in the output mode and of the most recently-read file open
      *> in the input mode."
      *>
      *> GR7 governs "the CLOSE statement WITHOUT the UNIT phrase" only,
      *> so the CLOSE ... UNIT below cannot change availability at all
      *> (Table 14's Non-unit x CLOSE UNIT cell is symbol e: "The file
      *> remains in the open mode ... and no other action takes place").
      *> kb/Work PB6897: the CLOSE ... UNIT line shows only its status class, 0: the status is 07 "if the referenced
      *> file is on a non-reel/unit medium" and 00 on a reel/unit one, and which medium the ASSIGN literal names is
      *> the implementor's (at 85 §1985:VII.2.3.4 GR3; on the 2002 leg §2002:12.3.4.2 SR5, "The meaning and rules for the
      *> allowable specification of device-name-1 and the value of literal-1 are defined by the implementor"). The file
      *> stays open and the area unchanged in every category.
      *>
      *> The LAST line is WiseOwl COBOL's documented DETERMINATION, not the
      *> standard's answer: once no member of the group is open the area
      *> is UNAVAILABLE (GR7) and the standard defines nothing about
      *> referencing it, so docs/CONFORMANCE.md 7 (A.1 item 24) states
      *> that the storage keeps its last content. It is pinned here so
      *> determination cannot drift silently.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "pb235sra-a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST.
           SELECT FB ASSIGN TO "pb235sra-b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST.
       I-O-CONTROL.
           SAME RECORD AREA FOR FA FB.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 A-REC PIC X(6).
       FD FB.
       01 B-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01 A-ST PIC XX.
       01 B-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> Seed one record into each physical file.
           OPEN OUTPUT FA
           MOVE "AAAAAA" TO A-REC
           WRITE A-REC
           CLOSE FA
           OPEN OUTPUT FB
           MOVE "BBBBBB" TO B-REC
           WRITE B-REC
           CLOSE FB
      *> Both members open; a READ of FA puts A's record in the ONE
      *> shared area, so both record-names read it (12.4.6.4.4 GR2).
           OPEN INPUT FA
           OPEN INPUT FB
           READ FA AT END CONTINUE END-READ
           DISPLAY "READ-A=" A-ST " A=" A-REC " B=" B-REC
      *> 14.9.6.4 GR7 excludes the UNIT phrase, and Table 14's cell for
      *> it leaves the file OPEN, so nothing about the area changes.
           CLOSE FA UNIT
           DISPLAY "UNIT-A=" A-ST (1:1) " A=" A-REC " B=" B-REC
      *> A successful CLOSE of FA while FB - another file-name in the
      *> same SAME RECORD AREA clause - is OPEN: GR7 keeps the area
      *> AVAILABLE, so the record just read is still there.
           CLOSE FA
           DISPLAY "CLOSE-A=" A-ST " A=" A-REC " B=" B-REC
      *> FB is now the most recently-read file open in the input mode,
      *> so the shared area holds ITS record (12.4.6.4.4 GR2).
           READ FB AT END CONTINUE END-READ
           DISPLAY "READ-B=" B-ST " A=" A-REC " B=" B-REC
      *> No member of the group is open now: GR7 makes the area
      *> UNAVAILABLE. The value below is the DETERMINATION.
           CLOSE FB
           DISPLAY "CLOSE-B=" B-ST " A=" A-REC " B=" B-REC
           EXIT PROGRAM.
       END PROGRAM PB235SRA.
      *>--- test
      *> id: l1c28_same_sort_merge_area
      *> rules: [SR-12.4.6.4.3-1, GR-12.4.6.4.4-4, GR-12.4.6.4.4-5]
      *> accept: [85, 2002]
      *>---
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
       PROGRAM-ID. L1C28B.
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
       END PROGRAM L1C28B.
      *>--- test
      *> id: pb1087_same_clauses_legal
      *> rules: [SR-12.4.6.4.3-1, SR-12.4.6.4.3-5, SR-12.4.6.4.3-6, SR-12.4.6.4.3-7, SR-12.4.6.4.3-8, SR-12.4.6.4.3-9, SR-12.4.6.4.3-10, FMT-12.4.6.4.2]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1087 - THE LEGAL SPELLINGS NEXT TO THE SAME-CLAUSE RULES (negatives pb1087-same-*, pb1242-same-*).
      *>   12.4.6.4.3 SR7: a file other than a report/sort/merge file may be in one file-area, one record-area and one
      *>     or more sort-merge-area clauses. SR1: SORT and SORT-MERGE are equivalent (S1 uses SORT, S2 SORT-MERGE).
      *>   SR6: a sort file may be in one record-area and one sort-merge-area clause. SR5: a report file in ONE
      *>     file-area clause. SR9: the file-area clause (F1 F2) lies wholly inside the record-area clause (F1 F2 F3 S1)
      *>     and, by SR10, inside each sort-merge-area clause naming F1 or F2. SR8: both sort-merge-area clauses name a
      *>     sort file. F3 in a record-area clause AND a sort-merge-area clause is SR7's third permission.
      *>   GR2: the record-area clause makes F1, F2, F3 and S1 share ONE area, so a record moved into F1-REC is
      *>     what F2-REC, F3-REC and S1-REC hold (implicit redefinition aligned on the leftmost byte).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087OK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1087ok1.dat".
           SELECT F2 ASSIGN TO "pb1087ok2.dat".
           SELECT F3 ASSIGN TO "pb1087ok3.dat".
           SELECT F4 ASSIGN TO "pb1087ok4.dat".
           SELECT S1 ASSIGN TO "pb1087oks1.dat".
           SELECT S2 ASSIGN TO "pb1087oks2.dat".
           SELECT R1 ASSIGN TO "pb1087okr.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           SAME RECORD AREA FOR F1 F2 F3 S1
           SAME SORT AREA FOR S1 F1 F2
           SAME SORT-MERGE AREA FOR S2 F1 F2 F3
           SAME AREA FOR R1 F4.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       FD F4.
       01 F4-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       SD S2.
       01 S2-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           MOVE "SHARED" TO F1-REC
           DISPLAY F2-REC " " F3-REC " " S1-REC
           EXIT PROGRAM.
       END PROGRAM PB1087OK.
      *>--- test
      *> id: pb5250_same_record_area_partly_in_sort_area
      *> rules: [SR-12.4.6.4.3-10]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5250 - a SAME RECORD AREA clause (F1 F2) that shares F1 with a SAME SORT AREA clause (S1 F1) and
      *> omits F2 from it. §2023:12.4.6.4.3 SR10 asks only a FILE-AREA format SAME clause to lie inside the sort-merge-area
      *> clauses that name one of its files (§2002:12.3.6.2 SR10 the same). §1985:XI.2.5.3 SR5c says "that SAME clause",
      *> and the validated NIST program ST135A writes exactly this shape (SAME RECORD AREA FOR USELESS-FILE
      *> DEADWEIGHT-FILE beside SAME SORT SORTFILE-2E USELESS-FILE), so 1985 admits it too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5250Y.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "PB5250Y.TMP".
           SELECT F1 ASSIGN TO "PB5250Y1.DAT".
           SELECT F2 ASSIGN TO "PB5250Y2.DAT".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2
           SAME SORT AREA FOR S1 F1.
       DATA DIVISION.
       FILE SECTION.
       SD  S1.
       01  RS1 PIC X(4).
       FD  F1.
       01  RF1 PIC X(4).
       FD  F2.
       01  RF2 PIC X(4).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "PB5250Y OK".
           EXIT PROGRAM.
       END PROGRAM PB5250Y.
      *>--- test
      *> id: pb1087-same-file-not-in-file-control
      *> rules: [SR-12.4.6.4.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1087 - an operand (NOPE) that no FILE-CONTROL entry specifies.
      *>   cite.py --check 12.4.6.4.3 "File-name-1 and file-name-2 shall be specified in the FILE-CONTROL paragraph" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N11.dat".
           SELECT F2 ASSIGN TO "PB1087N12.dat".
           SELECT F3 ASSIGN TO "PB1087N13.dat".
           SELECT S1 ASSIGN TO "PB1087N1s.dat".
           SELECT R1 ASSIGN TO "PB1087N1r.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 NOPE.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: pb1087-same-external-file
      *> rules: [SR-12.4.6.4.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB1087 - F1 is described IS EXTERNAL.
      *>   cite.py --check 12.4.6.4.3 "File-name-1 and file-name-2 shall not reference an external file connector" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N21.dat".
           SELECT F2 ASSIGN TO "PB1087N22.dat".
           SELECT F3 ASSIGN TO "PB1087N23.dat".
           SELECT S1 ASSIGN TO "PB1087N2s.dat".
           SELECT R1 ASSIGN TO "PB1087N2r.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS EXTERNAL.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: l1c28_same_area_mixed_org
      *> rules: [SR-12.4.6.4.3-4, GR-12.4.6.4.4-1, 1985-SR-VII.2.13.3-4, 1985-GR-VII.2.13.4-1, 1985-GR-IX.2.8.3-2, 1985-SR-XI.2.5.3-6, 1985-GR-XIII.2.4.4-2]
      *> accept: [85]
      *>---
      *> ISO §2023:12.4.6.4.3 SR4 / §2023:12.4.6.4.4 GR1 — one file-area SAME
      *> clause over SEQUENTIAL, RELATIVE and INDEXED files with three
      *> different access modes, each opened in turn.
      *> SR4: "The files specified in a given SAME clause need not all
      *>   have the same organization or access."
      *>   cite.py: OK  §2023:12.4.6.4.3 SR4  (Syntax rules)
      *> GR1: "A file-area format SAME clause specifies that two or more
      *>   files referenced by file-name-1, file-name-2 are to use the
      *>   same memory area during processing. ... No more than one of
      *>   these files may be in the open mode at a given time."
      *>   cite.py: OK  §2023:12.4.6.4.4 GR1  (General rules)
      *> Derivation. SR4 makes this clause legal: FS is SEQUENTIAL
      *> ACCESS SEQUENTIAL, FR is RELATIVE ACCESS RANDOM, FI is INDEXED
      *> ACCESS DYNAMIC, so the program compiles. GR1: the three files
      *> share one area, and the program keeps at most ONE of them open
      *> at any time (each OPEN is preceded by the CLOSE of the other),
      *> so the sharing is transparent: every file keeps exactly the
      *> records written to it, which were written while a DIFFERENT
      *> member had previously used the shared area.
      *>   FS: written SEQ-A, SEQ-B; read sequentially -> SEQ-A, SEQ-B.
      *>   FR: key 2 = REL-2, key 1 = REL-1; random read 1 then 2.
      *>   FI: keys K2 then K1 written (dynamic access, random WRITE);
      *>   read NEXT after OPEN INPUT returns ascending key order:
      *>   K1 IDX-1, then K2 IDX-2.
      *> Each file's status after its last I-O is 00 (successful).
      *> A wrong implementation (a file's records clobbered by another
      *> member's use of the shared area, or SR4 violated by rejecting
      *> the mixed clause) changes these lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C28A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "L1C28AS.DAT"
               ORGANIZATION IS SEQUENTIAL ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT FR ASSIGN TO "L1C28AR.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-RK
               FILE STATUS IS ST-R.
           SELECT FI ASSIGN TO "L1C28AI.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS FI-K
               FILE STATUS IS ST-I.
       I-O-CONTROL.
           SAME AREA FOR FS FR FI.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 FS-REC PIC X(6).
       FD FR.
       01 FR-REC PIC X(8).
       FD FI.
       01 FI-REC.
          05 FI-K PIC XX.
          05 FI-D PIC X(6).
       WORKING-STORAGE SECTION.
       01 WS-RK PIC 9(4).
       01 ST-S PIC XX.
       01 ST-R PIC XX.
       01 ST-I PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FS
           MOVE "SEQ-A" TO FS-REC
           WRITE FS-REC
           MOVE "SEQ-B" TO FS-REC
           WRITE FS-REC
           CLOSE FS
           OPEN OUTPUT FR
           MOVE 2 TO WS-RK
           MOVE "REL-2" TO FR-REC
           WRITE FR-REC INVALID KEY CONTINUE END-WRITE
           MOVE 1 TO WS-RK
           MOVE "REL-1" TO FR-REC
           WRITE FR-REC INVALID KEY CONTINUE END-WRITE
           CLOSE FR
           OPEN OUTPUT FI
           MOVE "K2" TO FI-K
           MOVE "IDX-2" TO FI-D
           WRITE FI-REC INVALID KEY CONTINUE END-WRITE
           MOVE "K1" TO FI-K
           MOVE "IDX-1" TO FI-D
           WRITE FI-REC INVALID KEY CONTINUE END-WRITE
           CLOSE FI
           OPEN INPUT FS
           READ FS AT END CONTINUE END-READ
           DISPLAY "FS " FS-REC
           READ FS AT END CONTINUE END-READ
           DISPLAY "FS " FS-REC " " ST-S
           CLOSE FS
           OPEN INPUT FR
           MOVE 1 TO WS-RK
           READ FR INVALID KEY CONTINUE END-READ
           DISPLAY "FR " FR-REC
           MOVE 2 TO WS-RK
           READ FR INVALID KEY CONTINUE END-READ
           DISPLAY "FR " FR-REC " " ST-R
           CLOSE FR
           OPEN INPUT FI
           READ FI NEXT RECORD AT END CONTINUE END-READ
           DISPLAY "FI " FI-K " " FI-D
           READ FI NEXT RECORD AT END CONTINUE END-READ
           DISPLAY "FI " FI-K " " FI-D " " ST-I
           CLOSE FI
           EXIT PROGRAM.
       END PROGRAM L1C28A.
      *>--- test
      *> id: pb5250-same-sort-area-report-file
      *> rules: [SR-12.4.6.4.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5250 - §2002:12.3.6.2 SR5 / ISO §2023:12.4.6.4.3 SR5: a report file "shall not be specified in a
      *> record-area format or sort-merge-area format SAME clause". COBOL2738 from 2002; the 1985 twin
      *> pb5250_same_sort_area_report_file_85 accepts it (§1985:XIII.2.4.3 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5250B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5250B.TXT".
           SELECT SRT-FILE ASSIGN TO "PB5250B.TMP".
       I-O-CONTROL.
           SAME SORT AREA FOR SRT-FILE RPT-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       SD  SRT-FILE.
       01  SRT-REC PIC X(80).
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  RPT-LINE TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE RPT-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "PB5250B OK".
           STOP RUN.
      *>--- test
      *> id: pb1087-same-sort-file-file-area
      *> rules: [SR-12.4.6.4.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB1087 - the sort file S1 in a file-area format clause.
      *>   cite.py --check 12.4.6.4.3 "A given file-name that represents a sort or merge file may be specified in one record-area format SAME clause" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N51.dat".
           SELECT F2 ASSIGN TO "PB1087N52.dat".
           SELECT F3 ASSIGN TO "PB1087N53.dat".
           SELECT S1 ASSIGN TO "PB1087N5s.dat".
           SELECT R1 ASSIGN TO "PB1087N5r.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 S1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: pb1087-same-sort-file-two-record-areas
      *> rules: [SR-12.4.6.4.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB1087 - the sort file S1 in TWO record-area format clauses.
      *>   cite.py --check 12.4.6.4.3 "A given file-name that represents a sort or merge file may be specified in one record-area format SAME clause" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N61.dat".
           SELECT F2 ASSIGN TO "PB1087N62.dat".
           SELECT F3 ASSIGN TO "PB1087N63.dat".
           SELECT S1 ASSIGN TO "PB1087N6s.dat".
           SELECT R1 ASSIGN TO "PB1087N6r.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 S1
           SAME RECORD AREA FOR F2 S1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
