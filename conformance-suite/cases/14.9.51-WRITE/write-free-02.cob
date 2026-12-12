*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1587_write_released_to_input_reader
*> rules: [GR-14.9.51.4-12, GR-9.1.15-2, DOC-A.1-164]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1587 - a record a WRITE released is in the physical
      *> file when the WRITE returns, so a second file connector open
      *> for input on the same physical file READs it, whatever the
      *> writer's sharing mode admits beside it.
      *>
      *> "The successful execution of a WRITE statement releases a
      *> logical record to the operating environment."
      *>   cite.py: OK  §2023:14.9.51.4 GR12  (General rules)
      *> "The sharing with read only mode restricts concurrent access
      *> to a physical file through file connectors other than this
      *> one, to input mode."
      *>   cite.py: OK  §2023:9.1.15 GR2  (Sharing mode)
      *> "If the file position indicator indicates that an optional
      *> input file is not present or that no next or previous logical
      *> record exists, the I-O status value associated with file-name-1
      *> is set to '10', the at end condition exists"
      *>   cite.py: OK  §2023:14.9.30.4 GR21  (General rules)
      *> "For a sequential READ statement, if the previous READ or START
      *> statement for the file connector was unsuccessful, then the
      *> READ statement is unsuccessful and the I-O status is set to
      *> '46'"
      *>   cite.py: OK  §2023:14.9.30.4 GR21  (General rules)
      *>
      *> The standard prints no buffering rule for a WRITE; GR12 is the
      *> whole of it, and §2023:9.1.15 GR2 lets the INPUT connector be open
      *> beside the READ ONLY writer, so what the writer released is
      *> what the reader meets. Until PB1587 a SHARING WITH READ ONLY
      *> writer held its records in its 4,096-byte input-output area
      *> (docs/CONFORMANCE.md DOC-A.1-164) and the reader met AT END.
      *>
      *> DERIVATION. W is the writer (READ ONLY), R the reader (ALL
      *> OTHER: Table 19 admits an INPUT request of that mode beside a
      *> READ ONLY OUTPUT or EXTEND connector). Each leg is one record
      *> sequential physical file.
      *>   A the file is empty: R's first READ is the at end condition
      *>     ('10'), handled by the AT END phrase, so no declarative.
      *>   B one record is released: R reads it ('00'), then the next
      *>     READ is '10' (no next record), then a READ with no AT END
      *>     phrase follows an unsuccessful READ: '46' (GR21), a status
      *>     no phrase handles, so the USE procedure on R runs.
      *>   C R reads record 1; the writer then releases two more; R's
      *>     next READs are records 2 and 3 (its read-ahead is not
      *>     served stale), then '10'.
      *>   D the writer is re-opened EXTEND with R open on the file:
      *>     the READ that follows the first released record is that
      *>     record, then '10'.
      *>   E a reader that states SHARING WITH READ ONLY is refused
      *>     beside the READ ONLY writer ('61', Table 19, a request
      *>     READ ONLY / INPUT against an existing read only / extend
      *>     connector), as is any opener beside a NO OTHER writer;
      *>     the refusal leaves both files as they were.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1587SEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT W ASSIGN TO "pb1587seq.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH READ ONLY
               FILE STATUS IS W-ST.
           SELECT R ASSIGN TO "pb1587seq.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS R-ST.
           SELECT R2 ASSIGN TO "pb1587seq.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH READ ONLY
               FILE STATUS IS R2-ST.
           SELECT N ASSIGN TO "pb1587seqn.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS N-ST.
           SELECT NR ASSIGN TO "pb1587seqn.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS NR-ST.
       DATA DIVISION.
       FILE SECTION.
       FD W.
       01 W-REC  PIC X(8).
       FD R.
       01 R-REC  PIC X(8).
       FD R2.
       01 R2-REC PIC X(8).
       FD N.
       01 N-REC  PIC X(8).
       FD NR.
       01 NR-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 W-ST   PIC XX.
       01 R-ST   PIC XX.
       01 R2-ST  PIC XX.
       01 N-ST   PIC XX.
       01 NR-ST  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON R.
       R-ERR-1.
           DISPLAY "DECLARATIVE R " R-ST.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT W
           DISPLAY "A OPEN W " W-ST
           OPEN INPUT R
           DISPLAY "A OPEN R " R-ST
           READ R
               AT END DISPLAY "A READ AT END " R-ST
               NOT AT END DISPLAY "A READ GOT " R-REC
           END-READ
           CLOSE R
           MOVE "RECORD-1" TO W-REC
           WRITE W-REC
           DISPLAY "B WRITE " W-ST
           OPEN INPUT R
           READ R
               AT END DISPLAY "B READ AT END " R-ST
               NOT AT END DISPLAY "B READ " R-ST " " R-REC
           END-READ
           READ R
               AT END DISPLAY "B READ2 AT END " R-ST
               NOT AT END DISPLAY "B READ2 " R-ST " " R-REC
           END-READ
           READ R
           DISPLAY "B READ3 " R-ST
           CLOSE R
           OPEN INPUT R
           READ R
           DISPLAY "C READ " R-ST " " R-REC
           MOVE "RECORD-2" TO W-REC
           WRITE W-REC
           DISPLAY "C WRITE " W-ST
           MOVE "RECORD-3" TO W-REC
           WRITE W-REC
           DISPLAY "C WRITE " W-ST
           READ R
           DISPLAY "C READ " R-ST " " R-REC
           READ R
           DISPLAY "C READ " R-ST " " R-REC
           READ R
               AT END DISPLAY "C READ AT END " R-ST
               NOT AT END DISPLAY "C READ GOT " R-REC
           END-READ
           CLOSE R
           CLOSE W
           OPEN EXTEND W
           DISPLAY "D OPEN W " W-ST
           OPEN INPUT R
           DISPLAY "D OPEN R " R-ST
           READ R
           DISPLAY "D READ " R-ST " " R-REC
           MOVE "RECORD-4" TO W-REC
           WRITE W-REC
           DISPLAY "D WRITE " W-ST
           READ R
           DISPLAY "D READ " R-ST " " R-REC
           READ R
           DISPLAY "D READ " R-ST " " R-REC
           READ R
           DISPLAY "D READ " R-ST " " R-REC
           READ R
               AT END DISPLAY "D READ AT END " R-ST
               NOT AT END DISPLAY "D READ GOT " R-REC
           END-READ
           OPEN INPUT R2
           DISPLAY "E OPEN R2 " R2-ST
           CLOSE R
           CLOSE W
           OPEN OUTPUT N
           DISPLAY "E OPEN N " N-ST
           OPEN INPUT NR
           DISPLAY "E OPEN NR " NR-ST
           MOVE "RECORD-9" TO N-REC
           WRITE N-REC
           DISPLAY "E WRITE N " N-ST
           CLOSE N
           OPEN INPUT NR
           DISPLAY "E OPEN NR " NR-ST
           READ NR
           DISPLAY "E READ NR " NR-ST " " NR-REC
           CLOSE NR
           GOBACK.
END PROGRAM PB1587SEQ.
*>--- test
*> id: pb713_shared_extend_open_2002
*> rules: [GR-14.9.51.4-18]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB713E02.
      *> kb/Work PB713 at the COBOL-2002 FLOOR — the shared OPEN EXTEND on
      *> every organization and framing that is legal in this edition.
      *>
      *> The full matrix is 2023/pb713_shared_extend_open; this is the
      *> subset that survives the edition floor, and the split is a fact
      *> about the constructs rather than a convenience. ORGANIZATION IS
      *> LINE SEQUENTIAL is COBOL-2023 (12.4.5.10.3 GR2; kb/Work PB688), so
      *> its four cases cannot appear here at all. What CAN, and does:
      *> record sequential FIXED width, record sequential RECORD VARYING —
      *> which is the framing whose whole-store probe carried the SAME
      *> defect as the reported line-sequential one — plus the RELATIVE and
      *> INDEXED organizations, and the two sharing spellings 14.9.27.3 SR8
      *> does not force a LOCK MODE clause onto.
      *>
      *> THE RULES. 14.9.27.4 GR1: "The execution of the OPEN statement
      *> causes the value of the I-O status associated with file-name-1 to
      *> be updated to one of the values in 9.1.13, I-O status"; 14.9.27.4 GR25: "If
      *> the execution of the OPEN statement is unsuccessful, the file is
      *> not affected". A status is the only outcome the standard offers —
      *> the runtime used to measure the EXTEND write-ordinal base from a
      *> second host handle on the path it had just opened for WRITE, and
      *> the host's refusal escaped the run unit as an unhandled exception.
      *> 9.1.15 3) is what makes the shape legal: "The sharing with all
      *> other mode allows concurrent access to a physical file through
      *> other file connectors specifying input, I-O, or extend mode".
      *>
      *> WHAT THE APPEND HAS TO DO. 14.9.27.4 GR15: "When the EXTEND phrase
      *> is specified, the OPEN statement positions the file immediately
      *> after the last logical record for that file." 14.9.51.4 GR18: "If
      *> there are records in the physical file, the first record written
      *> after the execution of the OPEN statement with the EXTEND phrase
      *> is the successor of the last record in the physical file"; GR19
      *> fixes the measurement point for the shared case: "the added
      *> records follow the records present in the physical file when it
      *> was opened". Hence AAAA then BBBB, in that order, everywhere.
      *> 14.9.51.4 GR29 a) — the relative extend's first released record is
      *> "assigned a record number that is one greater than the highest
      *> relative record number existing in the physical file", so R-K is
      *> 0002 over a file holding RRN 1. GR38 — the indexed extend's first
      *> released record "shall have a prime record key whose value is
      *> greater than the highest prime record key value existing in the
      *> physical file when it was opened", so K006 follows K002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> record sequential, FIXED width — the arm that never crashed, kept
      *> as the control that proves the harness is measuring the difference
           SELECT FF ASSIGN TO "pb713f2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-F.
      *> record sequential, RECORD VARYING — the confirmed sibling of the
      *> reported defect: its write-base probe was RecordFraming's
      *> whole-store read, refused for the identical share-mode reason
           SELECT FV ASSIGN TO "pb713v2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-V.
      *> LOCK MODE clause and no SHARING clause — 9.1.15's undetermined
      *> implementor default ("If no specification is made in either
      *> location, the implementor defines the sharing mode in which the
      *> file is opened")
           SELECT FK ASSIGN TO "pb713k2.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-K.
      *> SHARING WITH NO OTHER — 9.1.15 1), exclusive, record locks ignored
           SELECT FN ASSIGN TO "pb713n2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS ST-N.
           SELECT FR ASSIGN TO "pb713r2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS R-K
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT FX ASSIGN TO "pb713x2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-X.
      *> no file-control clause at all: the OPEN statement's own SHARING
      *> phrase is what makes the connector a 9.1.15 participant. READ
      *> ONLY, not ALL, because SR8 admits the ALL phrase only when "the
      *> LOCK MODE clause shall be specified in the file control entry for
      *> file-name-1", which this entry by construction has not got.
           SELECT FP ASSIGN TO "pb713p2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-P.
       DATA DIVISION.
       FILE SECTION.
       FD FF.
       01 F-REC PIC X(4).
       FD FV
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON V-LEN.
       01 V-REC PIC X(8).
       FD FK.
       01 K-REC PIC X(4).
       FD FN.
       01 N-REC PIC X(4).
       FD FR.
       01 R-REC PIC X(4).
       FD FX.
       01 X-REC.
          05 X-KEY PIC X(4).
          05 X-VAL PIC X(3).
       FD FP.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 V-LEN PIC 9(4).
       01 R-K   PIC 9(4).
       01 ST-F  PIC XX.
       01 ST-V  PIC XX.
       01 ST-K  PIC XX.
       01 ST-N  PIC XX.
       01 ST-R  PIC XX.
       01 ST-X  PIC XX.
       01 ST-P  PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ---- record sequential, fixed ----------------------------
           OPEN OUTPUT FF
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           CLOSE FF
           OPEN EXTEND FF
           DISPLAY "F-EXT=" ST-F
           MOVE "BBBB" TO F-REC
           WRITE F-REC
           DISPLAY "F-W=" ST-F
           CLOSE FF
           OPEN INPUT FF
           READ FF AT END CONTINUE END-READ
           DISPLAY "F-1=" F-REC
           READ FF AT END CONTINUE END-READ
           DISPLAY "F-2=" F-REC
           CLOSE FF
      *> ---- record sequential, RECORD VARYING -------------------
           OPEN OUTPUT FV
           MOVE 4 TO V-LEN
           MOVE "AAAA" TO V-REC
           WRITE V-REC
           CLOSE FV
           OPEN EXTEND FV
           DISPLAY "V-EXT=" ST-V
           MOVE 5 TO V-LEN
           MOVE "BBBBB" TO V-REC
           WRITE V-REC
           DISPLAY "V-W=" ST-V
           CLOSE FV
           OPEN INPUT FV
           READ FV AT END CONTINUE END-READ
           DISPLAY "V-1=" V-LEN " " V-REC(1:V-LEN)
           READ FV AT END CONTINUE END-READ
           DISPLAY "V-2=" V-LEN " " V-REC(1:V-LEN)
           CLOSE FV
      *> ---- LOCK MODE only --------------------------------------
           OPEN OUTPUT FK
           MOVE "AAAA" TO K-REC
           WRITE K-REC
           CLOSE FK
           OPEN EXTEND FK
           DISPLAY "K-EXT=" ST-K
           MOVE "BBBB" TO K-REC
           WRITE K-REC
           DISPLAY "K-W=" ST-K
           CLOSE FK
           OPEN INPUT FK
           READ FK AT END CONTINUE END-READ
           DISPLAY "K-1=" K-REC
           READ FK AT END CONTINUE END-READ
           DISPLAY "K-2=" K-REC
           CLOSE FK
      *> ---- SHARING WITH NO OTHER -------------------------------
           OPEN OUTPUT FN
           MOVE "AAAA" TO N-REC
           WRITE N-REC
           CLOSE FN
           OPEN EXTEND FN
           DISPLAY "N-EXT=" ST-N
           MOVE "BBBB" TO N-REC
           WRITE N-REC
           DISPLAY "N-W=" ST-N
           CLOSE FN
           OPEN INPUT FN
           READ FN AT END CONTINUE END-READ
           DISPLAY "N-1=" N-REC
           READ FN AT END CONTINUE END-READ
           DISPLAY "N-2=" N-REC
           CLOSE FN
      *> ---- relative --------------------------------------------
           OPEN OUTPUT FR
           MOVE "AAAA" TO R-REC
           WRITE R-REC
           CLOSE FR
           OPEN EXTEND FR
           DISPLAY "R-EXT=" ST-R
           MOVE "BBBB" TO R-REC
           WRITE R-REC
           DISPLAY "R-W=" ST-R " R-K=" R-K
           CLOSE FR
           OPEN INPUT FR
           READ FR AT END CONTINUE END-READ
           DISPLAY "R-1=" R-K " " R-REC
           READ FR AT END CONTINUE END-READ
           DISPLAY "R-2=" R-K " " R-REC
           CLOSE FR
      *> ---- indexed ---------------------------------------------
           OPEN OUTPUT FX
           MOVE "K002" TO X-KEY
           MOVE "V02" TO X-VAL
           WRITE X-REC
           CLOSE FX
           OPEN EXTEND FX
           DISPLAY "X-EXT=" ST-X
           MOVE "K006" TO X-KEY
           MOVE "V06" TO X-VAL
           WRITE X-REC
           DISPLAY "X-W=" ST-X
           CLOSE FX
           OPEN INPUT FX
           READ FX AT END CONTINUE END-READ
           DISPLAY "X-1=" X-REC
           READ FX AT END CONTINUE END-READ
           DISPLAY "X-2=" X-REC
           CLOSE FX
      *> ---- the OPEN statement's own SHARING phrase --------------
           OPEN OUTPUT FP
           MOVE "AAAA" TO P-REC
           WRITE P-REC
           CLOSE FP
           OPEN EXTEND SHARING WITH READ ONLY FP
           DISPLAY "P-EXT=" ST-P
           MOVE "BBBB" TO P-REC
           WRITE P-REC
           DISPLAY "P-W=" ST-P
           CLOSE FP
           OPEN INPUT FP
           READ FP AT END CONTINUE END-READ
           DISPLAY "P-1=" P-REC
           READ FP AT END CONTINUE END-READ
           DISPLAY "P-2=" P-REC
           CLOSE FP
           GOBACK.
END PROGRAM PB713E02.
*>--- test
*> id: pb713_shared_extend_open_2023
*> rules: [GR-14.9.51.4-18]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB713EXT.
      *> kb/Work PB713 — a sharing-active OPEN EXTEND must complete with
      *> an I-O status, on EVERY organization and EVERY on-disk framing.
      *>
      *> 14.9.27.4 GR1: "The execution of the OPEN statement causes the
      *> value of the I-O status associated with file-name-1 to be updated
      *> to one of the values in 9.1.13, I-O status", and 14.9.27.4 GR25: "If the
      *> execution of the OPEN statement is unsuccessful, the file is not
      *> affected". A status is the ONLY outcome the standard offers; the
      *> residual host failure has its own value, 9.1.13.6 1) '30'. Until
      *> this program's fix the runtime measured the EXTEND write-ordinal
      *> base from a SECOND handle on the path it had just opened for
      *> WRITE, and the host's refusal of that handle escaped the run unit
      *> as an unhandled exception — no status, no USE declarative, no
      *> diagnostic. Line sequential and RECORD VARYING died; fixed-width
      *> record sequential measured a file LENGTH, took no handle, and
      *> passed. One dispatch, three arms, one arm tested.
      *>
      *> 9.1.15 3) is what makes the shape legal in the first place: "The
      *> sharing with all other mode allows concurrent access to a
      *> physical file through other file connectors specifying input,
      *> I-O, or extend mode". 14.9.27.3 SR8 is why the corpus
      *> under-covers it — the ALL spelling forces a companion clause:
      *> "if the sharing phrase is omitted from the OPEN statement and the
      *> ALL phrase is specified in the SHARING clause of the file control
      *> entry for file-name-1 or if the ALL phrase is specified on the
      *> OPEN statement, the LOCK MODE clause shall be specified in the
      *> file control entry for file-name-1". FN and FP below carry the
      *> two spellings SR8 does NOT constrain, and FK the LOCK-MODE-only
      *> one whose sharing mode is 9.1.15's undetermined implementor
      *> default.
      *>
      *> WHAT THE APPEND HAS TO DO. 14.9.27.4 GR15: "When the EXTEND
      *> phrase is specified, the OPEN statement positions the file
      *> immediately after the last logical record for that file."
      *> 14.9.51.4 GR18: "If there are records in the physical file, the
      *> first record written after the execution of the OPEN statement
      *> with the EXTEND phrase is the successor of the last record in the
      *> physical file", and GR19 fixes the measurement POINT for the
      *> shared case: "the added records follow the records present in the
      *> physical file when it was opened". So every read-back below is
      *> AAAA then BBBB, in that order, and never one record alone.
      *>
      *> Two organization-specific consequences of the same positioning:
      *> 14.9.51.4 GR29 a) — under extend "the first record released after
      *> the OPEN is assigned a record number that is one greater than the
      *> highest relative record number existing in the physical file",
      *> moved into the RELATIVE KEY item, so R-K reads 0002 over a file
      *> holding RRN 1. 14.9.51.4 GR38 — the indexed extend's first
      *> released record "shall have a prime record key whose value is
      *> greater than the highest prime record key value existing in the
      *> physical file when it was opened", so K006 follows K002.
      *>
      *> EDITION. The matrix spans two floors. ORGANIZATION IS LINE
      *> SEQUENTIAL is COBOL-2023 (12.4.5.10.3 GR2, kb/Work PB688), while
      *> the SHARING and LOCK MODE clauses and the OPEN SHARING phrase are
      *> COBOL-2002 - so the LINE SEQUENTIAL half of this program is legal
      *> only here, and its record-sequential, relative and indexed half is
      *> proved at the 2002 floor by the sibling 2002/pb713_shared_extend
      *> _open (PB713E02), which is that subset and nothing else. None of
      *> the rules cited above is edition-differentiated and the runtime
      *> path carries no --std axis, so 2014 executes the identical code;
      *> the acceptance axis is the VersionConformancePass gate on
      *> FileOrganizationLineSequential2023 / FileSharingClause2002 /
      *> LockModeClause2002, checked by the version matrix.
      *> SharedExtendOpenDriftTests holds the whole (organization x framing
      *> x spelling) matrix at the runtime level, where there is no edition.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> line sequential + SHARING ALL OTHER + LOCK MODE — the reported repro
           SELECT FL ASSIGN TO "pb713l.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-L.
      *> record sequential, FIXED width — the arm that always passed
           SELECT FF ASSIGN TO "pb713f.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-F.
      *> record sequential, RECORD VARYING — the confirmed sibling
           SELECT FV ASSIGN TO "pb713v.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-V.
      *> LOCK MODE clause and no SHARING clause — 9.1.15's undetermined default
           SELECT FK ASSIGN TO "pb713k.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-K.
      *> SHARING WITH NO OTHER — 9.1.15 1), exclusive, record locks ignored
           SELECT FN ASSIGN TO "pb713n.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS ST-N.
           SELECT FR ASSIGN TO "pb713r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS R-K
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT FX ASSIGN TO "pb713x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-X.
      *> no file-control clause at all: the OPEN statement's own phrase
           SELECT FP ASSIGN TO "pb713p.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS ST-P.
       DATA DIVISION.
       FILE SECTION.
       FD FL.
       01 L-REC PIC X(4).
       FD FF.
       01 F-REC PIC X(4).
       FD FV
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON V-LEN.
       01 V-REC PIC X(8).
       FD FK.
       01 K-REC PIC X(4).
       FD FN.
       01 N-REC PIC X(4).
       FD FR.
       01 R-REC PIC X(4).
       FD FX.
       01 X-REC.
          05 X-KEY PIC X(4).
          05 X-VAL PIC X(3).
       FD FP.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 V-LEN PIC 9(4).
       01 R-K   PIC 9(4).
       01 ST-L  PIC XX.
       01 ST-F  PIC XX.
       01 ST-V  PIC XX.
       01 ST-K  PIC XX.
       01 ST-N  PIC XX.
       01 ST-R  PIC XX.
       01 ST-X  PIC XX.
       01 ST-P  PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ---- line sequential, SHARING ALL OTHER ------------------
           OPEN OUTPUT FL
           MOVE "AAAA" TO L-REC
           WRITE L-REC
           CLOSE FL
           OPEN EXTEND FL
           DISPLAY "L-EXT=" ST-L
           MOVE "BBBB" TO L-REC
           WRITE L-REC
           DISPLAY "L-W=" ST-L
           CLOSE FL
           OPEN INPUT FL
           READ FL AT END CONTINUE END-READ
           DISPLAY "L-1=" L-REC
           READ FL AT END CONTINUE END-READ
           DISPLAY "L-2=" L-REC
           CLOSE FL
      *> ---- record sequential, fixed ----------------------------
           OPEN OUTPUT FF
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           CLOSE FF
           OPEN EXTEND FF
           DISPLAY "F-EXT=" ST-F
           MOVE "BBBB" TO F-REC
           WRITE F-REC
           DISPLAY "F-W=" ST-F
           CLOSE FF
           OPEN INPUT FF
           READ FF AT END CONTINUE END-READ
           DISPLAY "F-1=" F-REC
           READ FF AT END CONTINUE END-READ
           DISPLAY "F-2=" F-REC
           CLOSE FF
      *> ---- record sequential, RECORD VARYING -------------------
           OPEN OUTPUT FV
           MOVE 4 TO V-LEN
           MOVE "AAAA" TO V-REC
           WRITE V-REC
           CLOSE FV
           OPEN EXTEND FV
           DISPLAY "V-EXT=" ST-V
           MOVE 5 TO V-LEN
           MOVE "BBBBB" TO V-REC
           WRITE V-REC
           DISPLAY "V-W=" ST-V
           CLOSE FV
           OPEN INPUT FV
           READ FV AT END CONTINUE END-READ
           DISPLAY "V-1=" V-LEN " " V-REC(1:V-LEN)
           READ FV AT END CONTINUE END-READ
           DISPLAY "V-2=" V-LEN " " V-REC(1:V-LEN)
           CLOSE FV
      *> ---- LOCK MODE only --------------------------------------
           OPEN OUTPUT FK
           MOVE "AAAA" TO K-REC
           WRITE K-REC
           CLOSE FK
           OPEN EXTEND FK
           DISPLAY "K-EXT=" ST-K
           MOVE "BBBB" TO K-REC
           WRITE K-REC
           DISPLAY "K-W=" ST-K
           CLOSE FK
           OPEN INPUT FK
           READ FK AT END CONTINUE END-READ
           DISPLAY "K-1=" K-REC
           READ FK AT END CONTINUE END-READ
           DISPLAY "K-2=" K-REC
           CLOSE FK
      *> ---- SHARING WITH NO OTHER -------------------------------
           OPEN OUTPUT FN
           MOVE "AAAA" TO N-REC
           WRITE N-REC
           CLOSE FN
           OPEN EXTEND FN
           DISPLAY "N-EXT=" ST-N
           MOVE "BBBB" TO N-REC
           WRITE N-REC
           DISPLAY "N-W=" ST-N
           CLOSE FN
           OPEN INPUT FN
           READ FN AT END CONTINUE END-READ
           DISPLAY "N-1=" N-REC
           READ FN AT END CONTINUE END-READ
           DISPLAY "N-2=" N-REC
           CLOSE FN
      *> ---- relative --------------------------------------------
           OPEN OUTPUT FR
           MOVE "AAAA" TO R-REC
           WRITE R-REC
           CLOSE FR
           OPEN EXTEND FR
           DISPLAY "R-EXT=" ST-R
           MOVE "BBBB" TO R-REC
           WRITE R-REC
           DISPLAY "R-W=" ST-R " R-K=" R-K
           CLOSE FR
           OPEN INPUT FR
           READ FR AT END CONTINUE END-READ
           DISPLAY "R-1=" R-K " " R-REC
           READ FR AT END CONTINUE END-READ
           DISPLAY "R-2=" R-K " " R-REC
           CLOSE FR
      *> ---- indexed ---------------------------------------------
           OPEN OUTPUT FX
           MOVE "K002" TO X-KEY
           MOVE "V02" TO X-VAL
           WRITE X-REC
           CLOSE FX
           OPEN EXTEND FX
           DISPLAY "X-EXT=" ST-X
           MOVE "K006" TO X-KEY
           MOVE "V06" TO X-VAL
           WRITE X-REC
           DISPLAY "X-W=" ST-X
           CLOSE FX
           OPEN INPUT FX
           READ FX AT END CONTINUE END-READ
           DISPLAY "X-1=" X-REC
           READ FX AT END CONTINUE END-READ
           DISPLAY "X-2=" X-REC
           CLOSE FX
      *> ---- the OPEN statement's own SHARING phrase --------------
           OPEN OUTPUT FP
           MOVE "AAAA" TO P-REC
           WRITE P-REC
           CLOSE FP
           OPEN EXTEND SHARING WITH READ ONLY FP
           DISPLAY "P-EXT=" ST-P
           MOVE "BBBB" TO P-REC
           WRITE P-REC
           DISPLAY "P-W=" ST-P
           CLOSE FP
           OPEN INPUT FP
           READ FP AT END CONTINUE END-READ
           DISPLAY "P-1=" P-REC
           READ FP AT END CONTINUE END-READ
           DISPLAY "P-2=" P-REC
           CLOSE FP
           GOBACK.
END PROGRAM PB713EXT.
*>--- test
*> id: pb1191_line_sequential_record_category
*> rules: [GR-14.9.51.4-21]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1191 - ISO 14.9.51.4 GR21 / GR22 and 14.9.35.4 GR17
      *>   are keyed on RECORD-NAME-1's category, not on the file.
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If record-name-1
      *>   is specified implicitly or explicitly as national, a space is
      *>   defined to be the national space character"   -> OK
      *>   14.9.51.4 21)
      *>   python scripts/spec/cite.py --check 14.9.35.4 "then a
      *>   sufficient number of the space character is appended" -> OK
      *>   14.9.35.4 17) c)
      *>   python scripts/spec/cite.py --check 14.9.40.4 "elementary data
      *>   item of usage national and of category numeric" -> OK
      *>   14.9.40.4 7) a) (the standard's own test of a national record)
      *> MW has two record descriptions, a national one (MWN) and an
      *>   alphanumeric one (MWX). Every record description of an FD
      *>   redefines the same area (13.18.33.4 GR3), but a WRITE or a
      *>   REWRITE names ONE of them, and its space, its strip and its
      *>   encoding on the line are that record's own.
      *> Derivation (each line is read back through MR, a varying FD
      *>   whose DEPENDING item receives the number of characters in the
      *>   line, 14.9.30.4):
      *>   1  WRITE MWX holding 'AB' + six spaces: record-name-1 is
      *>      alphanumeric, so the trailing alphanumeric spaces are not
      *>      transferred (GR21): the line is 'AB', LEN 02.
      *>   2  WRITE MWN holding N'XY' + two national spaces: record-name-1
      *>      is national, so the trailing national spaces are not
      *>      transferred: the line is 'XY', LEN 02.
      *>   3  WRITE UWN, PIC 9(4) USAGE NATIONAL holding 42: an elementary
      *>      item of usage national and category numeric is a national
      *>      record, so its four national digits are the line '0042'.
      *>   4  The line 'ABCD' (written through RV, a plain four-byte
      *>      record) is replaced through RWX, PIC X(2), holding 'WX':
      *>      its two bytes are FEWER than the four being replaced, so
      *>      GR17 c) appends the alphanumeric space to four bytes, the
      *>      REWRITE succeeds and the line is 'WX' + two spaces, LEN
      *>      04. (RW also has a national record description, RWN,
      *>      whose area is wider than the line; the append is RWX's,
      *>      an alphanumeric space, never a national pair.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1191C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MW ASSIGN TO "pb1191cm.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT UW ASSIGN TO "pb1191cu.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT RW ASSIGN TO "pb1191cr.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT RV ASSIGN TO "pb1191cr.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT MR ASSIGN TO "pb1191cm.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT UR ASSIGN TO "pb1191cu.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT RR ASSIGN TO "pb1191cr.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD MW.
       01 MWN PIC N(4).
       01 MWX PIC X(8).
       FD UW.
       01 UWN PIC 9(4) USAGE NATIONAL.
       FD RW.
       01 RWN PIC N(4).
       01 RWX PIC X(2).
       FD RV.
       01 RVX PIC X(4).
       FD MR RECORD IS VARYING IN SIZE FROM 1 TO 20 DEPENDING ON RL.
       01 MRR PIC X(20).
       FD UR RECORD IS VARYING IN SIZE FROM 1 TO 20 DEPENDING ON RL.
       01 URR PIC X(20).
       FD RR RECORD IS VARYING IN SIZE FROM 1 TO 20 DEPENDING ON RL.
       01 RRR PIC X(20).
       WORKING-STORAGE SECTION.
       01 RL PIC 99.
       PROCEDURE DIVISION.
           OPEN OUTPUT MW
           MOVE "AB" TO MWX
           WRITE MWX
           MOVE N"XY" TO MWN
           WRITE MWN
           CLOSE MW
           OPEN INPUT MR
           READ MR
           DISPLAY "1 [" MRR(1:RL) "] LEN=" RL
           READ MR
           DISPLAY "2 [" MRR(1:RL) "] LEN=" RL
           CLOSE MR
           OPEN OUTPUT UW
           MOVE 42 TO UWN
           WRITE UWN
           CLOSE UW
           OPEN INPUT UR
           READ UR
           DISPLAY "3 [" URR(1:RL) "] LEN=" RL
           CLOSE UR
           OPEN OUTPUT RV
           MOVE "ABCD" TO RVX
           WRITE RVX
           CLOSE RV
           OPEN I-O RW
           READ RW
           MOVE "WX" TO RWX
           REWRITE RWX
           CLOSE RW
           OPEN INPUT RR
           READ RR
           DISPLAY "4 [" RRR(1:RL) "] LEN=" RL
           CLOSE RR
           GOBACK.
END PROGRAM PB1191C.
*>--- test
*> id: pb1191_line_sequential_trailing_space_strip
*> rules: [GR-14.9.51.4-21, GR-14.9.51.4-22]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1191 - ISO 14.9.51.4 GR21 / GR22 for a LINE SEQUENTIAL file.
      *> cite.py --check 14.9.51.4 "any spaces to the right of the
      *>   rightmost non-space character are not transferred" -> OK
      *>   14.9.51.4 21)
      *> GR21: the trailing SPACES are not transferred - for a file
      *>   description "not containing a RECORD clause with the DEPENDING
      *>   phrase"; GR22: with the phrase, the record is transferred at
      *>   data-name-1's length, spaces included. A space is the
      *>   alphanumeric SPACE character - not every Unicode white space.
      *> Derivation (each line is read back through a varying-length FD,
      *>   whose DEPENDING item receives the number of characters in the
      *>   line):
      *>   A  DEPENDING FD, record 'AB' with VL = 6: the line is 'AB' and
      *>      four spaces: LEN 06.
      *>   B  fixed FD, record 'AB' + U+00A0 + spaces: U+00A0 is not the
      *>      alphanumeric space, so only the spaces after it are dropped:
      *>      the line is 'AB' U+00A0: LEN 03.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1191.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT AW ASSIGN TO "pb1191a.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT AR ASSIGN TO "pb1191a.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT BW ASSIGN TO "pb1191b.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT BR ASSIGN TO "pb1191b.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD AW RECORD IS VARYING IN SIZE FROM 1 TO 10 DEPENDING ON VL.
       01 AWR PIC X(10).
       FD AR RECORD IS VARYING IN SIZE FROM 1 TO 10 DEPENDING ON RL.
       01 ARR PIC X(10).
       FD BW.
       01 BWR PIC X(8).
       FD BR RECORD IS VARYING IN SIZE FROM 1 TO 10 DEPENDING ON RL2.
       01 BRR PIC X(10).
       WORKING-STORAGE SECTION.
       01 VL PIC 99.
       01 RL PIC 99.
       01 RL2 PIC 99.
       PROCEDURE DIVISION.
           OPEN OUTPUT AW
           MOVE "AB" TO AWR
           MOVE 6 TO VL
           WRITE AWR
           CLOSE AW
           OPEN INPUT AR
           READ AR
           DISPLAY "A LEN=" RL
           CLOSE AR
           OPEN OUTPUT BW
           MOVE "AB" TO BWR
           MOVE FUNCTION CHAR(161) TO BWR(3:1)
           WRITE BWR
           CLOSE BW
           OPEN INPUT BR
           READ BR
           DISPLAY "B LEN=" RL2
           CLOSE BR
           GOBACK.
END PROGRAM PB1191.
*>--- test
*> id: pb1027_plain_write_is_after_advancing
*> rules: [GR-14.9.51.4-25]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1027 -- a WRITE with no ADVANCING phrase acts as
      *> AFTER ADVANCING 1 LINE in EVERY state of the device, on a
      *> LINE SEQUENTIAL file too (the second arm of the write
      *> dispatch: 2023/pb964_ls_plain_write_after_after covers only
      *> the state after an AFTER write).
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   ADVANCING phrase is not used, automatic advancing shall be
      *>   provided by the implementor to act as if the user has
      *>   specified AFTER ADVANCING 1 LINE"      -> OK  §2023:14.9.51.4 GR25
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   physical file does not support vertical positioning, the
      *>   ADVANCING and END-OF-PAGE phrases are ignored"
      *>                                          -> OK  §2023:14.9.51.4 GR25
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the BEFORE
      *>   phrase is used, the line is presented before the
      *>   representation of the printed page is advanced"
      *>                                          -> OK  §2023:14.9.51.4 GR25e
      *> The 85 twin (85/pb1027_plain_write_is_after_advancing_85)
      *> derives the four expected strings for a record sequential
      *> file; a line sequential file ends its lines with the host
      *> newline, which the reader folds away (a CR is dropped; the LF
      *> ends the line), so the same strings hold here.
      *>   A  "BEFORE 1" then plain, then "AFTER 1", then plain:
      *>        AAA LF | LF BBB | LF CCC | LF DDD | LF
      *>        => AAA//BBB/CCC/DDD/
      *>   B  the same with every plain WRITE spelled AFTER ADVANCING
      *>      1 LINE. => AAA//BBB/CCC/DDD/
      *>   C  LINAGE IS 3 LINES TOP 1 BOTTOM 1, three plain WRITEs:
      *>      seven physical lines "" "" AAA BBB "" "" CCC (top margin,
      *>      the advance past body line 1, AAA on body line 2, BBB on
      *>      body line 3, bottom margin, next top margin, CCC on body
      *>      line 1 of page 2 -- AFTER's overflow presents ON that
      *>      line, §2023:14.9.51.4 GR26a). => //AAA/BBB///CCC/
      *>   D  the same with every WRITE spelled AFTER ADVANCING 1 LINE.
      *>      => //AAA/BBB///CCC/
      *>   E  A file with NO LINAGE clause that no ADVANCING phrase was
      *>      ever written to does not support vertical positioning
      *>      (Annex A.3 item 37, the implementor's determination in
      *>      docs/CONFORMANCE.md section 4), so GR25's first
      *>      sentence leaves nothing to position: each plain WRITE is
      *>      the record and its line end, with no leading empty line.
      *>      => AAA/BBB/
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1027LS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PA ASSIGN TO "pb1027ls-a.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT PB ASSIGN TO "pb1027ls-b.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT PC ASSIGN TO "pb1027ls-c.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT PD ASSIGN TO "pb1027ls-d.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT PE ASSIGN TO "pb1027ls-e.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT BY-IN ASSIGN USING WS-NAME
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD PA.
       01 PA-REC PIC X(3).
       FD PB.
       01 PB-REC PIC X(3).
       FD PC LINAGE IS 3 LINES LINES AT TOP 1 LINES AT BOTTOM 1.
       01 PC-REC PIC X(3).
       FD PD LINAGE IS 3 LINES LINES AT TOP 1 LINES AT BOTTOM 1.
       01 PD-REC PIC X(3).
       FD PE.
       01 PE-REC PIC X(3).
       FD BY-IN.
       01 BY-REC PIC X.
       WORKING-STORAGE SECTION.
       01 WS-NAME  PIC X(14).
       01 WS-EOF   PIC X.
       01 WS-LINE  PIC X(40).
       01 WS-PTR   PIC 99.
       01 WS-CH    PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PA
           MOVE "AAA" TO PA-REC
           WRITE PA-REC BEFORE ADVANCING 1 LINE
           MOVE "BBB" TO PA-REC
           WRITE PA-REC
           MOVE "CCC" TO PA-REC
           WRITE PA-REC AFTER ADVANCING 1 LINE
           MOVE "DDD" TO PA-REC
           WRITE PA-REC
           CLOSE PA
           OPEN OUTPUT PB
           MOVE "AAA" TO PB-REC
           WRITE PB-REC BEFORE ADVANCING 1 LINE
           MOVE "BBB" TO PB-REC
           WRITE PB-REC AFTER ADVANCING 1 LINE
           MOVE "CCC" TO PB-REC
           WRITE PB-REC AFTER ADVANCING 1 LINE
           MOVE "DDD" TO PB-REC
           WRITE PB-REC AFTER ADVANCING 1 LINE
           CLOSE PB
           OPEN OUTPUT PC
           MOVE "AAA" TO PC-REC
           WRITE PC-REC
           MOVE "BBB" TO PC-REC
           WRITE PC-REC
           MOVE "CCC" TO PC-REC
           WRITE PC-REC
           CLOSE PC
           OPEN OUTPUT PD
           MOVE "AAA" TO PD-REC
           WRITE PD-REC AFTER ADVANCING 1 LINE
           MOVE "BBB" TO PD-REC
           WRITE PD-REC AFTER ADVANCING 1 LINE
           MOVE "CCC" TO PD-REC
           WRITE PD-REC AFTER ADVANCING 1 LINE
           CLOSE PD
           OPEN OUTPUT PE
           MOVE "AAA" TO PE-REC
           WRITE PE-REC
           MOVE "BBB" TO PE-REC
           WRITE PE-REC
           CLOSE PE
           MOVE "pb1027ls-a.dat" TO WS-NAME
           PERFORM SHOW-FILE
           DISPLAY "A=" WS-LINE
           MOVE "pb1027ls-b.dat" TO WS-NAME
           PERFORM SHOW-FILE
           DISPLAY "B=" WS-LINE
           MOVE "pb1027ls-c.dat" TO WS-NAME
           PERFORM SHOW-FILE
           DISPLAY "C=" WS-LINE
           MOVE "pb1027ls-d.dat" TO WS-NAME
           PERFORM SHOW-FILE
           DISPLAY "D=" WS-LINE
           MOVE "pb1027ls-e.dat" TO WS-NAME
           PERFORM SHOW-FILE
           DISPLAY "E=" WS-LINE
           GOBACK.
       SHOW-FILE.
           MOVE SPACES TO WS-LINE
           MOVE 1 TO WS-PTR
           MOVE "N" TO WS-EOF
           OPEN INPUT BY-IN
           PERFORM UNTIL WS-EOF = "Y"
               READ BY-IN
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM SHOW-BYTE
               END-READ
           END-PERFORM
           CLOSE BY-IN.
       SHOW-BYTE.
           EVALUATE BY-REC
               WHEN X"0D" CONTINUE
               WHEN X"0A" MOVE "/" TO WS-CH
                          PERFORM APPEND-CH
               WHEN OTHER MOVE BY-REC TO WS-CH
                          PERFORM APPEND-CH
           END-EVALUATE.
       APPEND-CH.
           STRING WS-CH DELIMITED BY SIZE INTO WS-LINE
               WITH POINTER WS-PTR
           END-STRING.
END PROGRAM PB1027LS.
*>--- test
*> id: pb964_ls_plain_write_after_after
*> rules: [GR-14.9.51.4-25, DOC-A.1-114]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB964 -- a WRITE with no ADVANCING phrase, after a
      *> WRITE ... AFTER ADVANCING, on a LINE SEQUENTIAL file.
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   ADVANCING phrase is not used, automatic advancing shall be
      *>   provided by the implementor to act as if the user has
      *>   specified AFTER ADVANCING 1 LINE."    -> OK  §2023:14.9.51.4 GR25
      *>   python scripts/spec/cite.py --check 14.9.51.4 "the line is
      *>   presented after the representation of the printed page is
      *>   advanced"                             -> OK  §2023:14.9.51.4 GR25f
      *> The AFTER write advances, then presents AAAAA on a line it
      *> leaves open; each plain WRITE advances one line FIRST, ending
      *> that line, and presents its record on the next one. So the
      *> file holds four lines: an empty one, AAAAA, BBBBB, CCCCC --
      *> never AAAAABBBBB on one line (the weld PB964 removed).
      *> LINE SEQUENTIAL is a COBOL-2023 organization (§2023:12.4.5.10.3
      *> GR2), so the observation lives here. The physical bytes are
      *> read back through a second FD over the same file with a
      *> ONE-character record sequential record (§2023:12.4.5.10.3 GR3),
      *> because a same-width line sequential read-back splits a
      *> welded line again and hides the defect. Each byte displays as
      *> itself and LF as "/"; a CR is not shown, because the line
      *> delimiter is the HOST newline -- CR LF on Windows, LF on Linux
      *> and macOS (docs/CONFORMANCE.md DOC-A.1-114, kb/Work PB1540) --
      *> and it is the LF that ends the line on every host.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB964LSW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LS-OUT ASSIGN TO "pb964lsw.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT BY-IN ASSIGN TO "pb964lsw.txt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD LS-OUT.
       01 LS-REC PIC X(5).
       FD BY-IN.
       01 BY-REC PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF   PIC X VALUE "N".
       01 WS-LINE  PIC X(40) VALUE SPACES.
       01 WS-PTR   PIC 99 VALUE 1.
       01 WS-LINES PIC 9 VALUE 0.
       01 WS-CH    PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LS-OUT
           MOVE "AAAAA" TO LS-REC
           WRITE LS-REC AFTER ADVANCING 1 LINE
           MOVE "BBBBB" TO LS-REC
           WRITE LS-REC
           MOVE "CCCCC" TO LS-REC
           WRITE LS-REC
           CLOSE LS-OUT
           OPEN INPUT BY-IN
           PERFORM UNTIL WS-EOF = "Y"
               READ BY-IN
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM SHOW-BYTE
               END-READ
           END-PERFORM
           CLOSE BY-IN
           DISPLAY "BYTES=" WS-LINE
           DISPLAY "LINES=" WS-LINES
           GOBACK.
       SHOW-BYTE.
           EVALUATE BY-REC
               WHEN X"0D" CONTINUE
               WHEN X"0A" MOVE "/" TO WS-CH
                          ADD 1 TO WS-LINES
                          PERFORM APPEND-CH
               WHEN OTHER MOVE BY-REC TO WS-CH
                          PERFORM APPEND-CH
           END-EVALUATE.
       APPEND-CH.
           STRING WS-CH DELIMITED BY SIZE INTO WS-LINE
               WITH POINTER WS-PTR
           END-STRING.
END PROGRAM PB964LSW.
*>--- test
*> id: pb854_eop_perform_when
*> rules: [GR-14.9.51.4-27]
*> accept: [2023]
*> portable: unverified
*>---
       >>TURN EC-I-O-EOP EC-I-O-EOP-OVERFLOW CHECKING ON
      *> kb/Work PB854 -- §2023:14.9.51.4 GR27c: the exception-checking
      *> PERFORM's WHEN leg of the end-of-page routing. Its declarative
      *> and phrase legs are pinned at their introducing edition by
      *> conformance:cases/14.9.51-WRITE/pb854_write_eop_exception_conditions; the
      *> exception-checking PERFORM is COBOL-2023, so this leg lives here.
      *>   python scripts/spec/cite.py --check 14.9.51.4 "and the WRITE
      *>   statement is specified in a statement that is in
      *>   imperative-statement-1 of an exception-checking PERFORM
      *>   statement"                          -> OK  §2023:14.9.51.4 GR27c
      *>
      *> LINAGE IS 3 LINES WITH FOOTING AT 2, counter 1 at OPEN OUTPUT
      *> (§2023:13.18.34.4 GR7d), one line per plain WRITE (GR7 c) 3):
      *>   L1 -> 2, GR26 b): EC-I-O-EOP; no END-OF-PAGE phrase, so the
      *>         matching WHEN takes it (c)) and the USE declarative for
      *>         the same name does NOT run (§2023:14.9.28.4 GR17: "Any USE
      *>         declarative that would normally match ... is ignored").
      *>   L2 -> 3, GR26 b): the END-OF-PAGE phrase is specified, so b)
      *>         transfers to it and c) does not apply -- no WHEN line.
      *>   L3 -> 4 > 3, GR26 a): EC-I-O-EOP-OVERFLOW, outside any
      *>         PERFORM, and the only declarative is for EC-I-O-EOP --
      *>         so nothing runs (e)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB854WHN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb854w.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF LINAGE IS 3 LINES WITH FOOTING AT 2.
       01 PREC PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-EOP.
       D1P.
           DISPLAY "DECL-EOP".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRTF
           PERFORM
               WRITE PREC FROM "L1"
           WHEN EC-I-O-EOP
               DISPLAY "WHEN-EOP " FUNCTION EXCEPTION-STATUS
           END-PERFORM
           PERFORM
               WRITE PREC FROM "L2" AT END-OF-PAGE DISPLAY "PHRASE"
               END-WRITE
           WHEN EC-I-O-EOP
               DISPLAY "WHEN-EOP-2"
           END-PERFORM
           WRITE PREC FROM "L3"
           CLOSE PRTF
           DISPLAY "END"
           GOBACK.
END PROGRAM PB854WHN.
*>--- test
*> id: pb854_write_eop_exception_conditions
*> rules: [GR-14.9.51.4-27]
*> accept: [2002]
*> portable: unverified
*>---
       >>TURN EC-I-O-EOP EC-I-O-EOP-OVERFLOW CHECKING ON
      *> kb/Work PB854 -- §2023:14.9.51.4 GR27a's two exception conditions
      *> are SET TO EXIST by an end-of-page WRITE, and GR27 b)-d) route
      *> them: to the END-OF-PAGE phrase when it is specified, otherwise
      *> to the applicable USE declarative.
      *>
      *> THE RULES.
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   end-of-page condition was caused by the action in General rule
      *>   26a, the EC-I-O-EOP-OVERFLOW exception condition is set to
      *>   exist."                            -> OK  §2023:14.9.51.4 GR27a
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   END-OF-PAGE phrase is not specified, and there is an applicable
      *>   USE declarative, control is transferred to that declarative."
      *>                                      -> OK  §2023:14.9.51.4 GR27d
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   END-OF-PAGE phrase is specified, control is transferred to
      *>   imperative-statement-1."           -> OK  §2023:14.9.51.4 GR27b
      *>
      *> THE PAGE. LINAGE IS 3 LINES WITH FOOTING AT 2: OPEN OUTPUT sets
      *> LINAGE-COUNTER to 1 (§2023:13.18.34.4 GR7d); each plain WRITE is a
      *> one-line advance (§2023:14.9.51.4 GR25, §2023:13.18.34.4 GR7c.3.
      *>   W1 -> counter 2: in the footing area, GR26 b) -> EC-I-O-EOP
      *>   W2 -> counter 3: in the footing area, GR26 b) -> EC-I-O-EOP
      *>   W3 -> 4 exceeds the page body: overflow, GR26 a), counter 1
      *>         -> EC-I-O-EOP-OVERFLOW
      *>   W4 -> counter 2: GR26 b) -> EC-I-O-EOP
      *>   W5 (AT END-OF-PAGE phrase) -> counter 3: GR26 b); the PHRASE
      *>         runs (b)) and the declarative does NOT (d) is "If the
      *>         END-OF-PAGE phrase is not specified") -- but the
      *>         condition still EXISTS (a)), so EXCEPTION-STATUS inside
      *>         the phrase names it.
      *>   The counter==page-size boundary is kb/Work PB686's recorded
      *>   determination (docs/CONFORMANCE.md §4).
      *>
      *> WHY EACH LEG CAN FAIL. With no mask bit (the defect), no
      *> DECL line prints and EXCEPTION-STATUS is spaces; with the two
      *> arms confused, W3 prints DECL-EOP; with the phrase not taking
      *> precedence, a DECL line prints before PHRASE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB854EOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb854.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF LINAGE IS 3 LINES WITH FOOTING AT 2.
       01 PREC PIC X(8).
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-EOP.
       D1P.
           DISPLAY "DECL-EOP " FUNCTION EXCEPTION-STATUS.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-EOP-OVERFLOW.
       D2P.
           DISPLAY "DECL-OVF " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRTF
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 4
               DISPLAY "W" N
               WRITE PREC FROM "LINE"
           END-PERFORM
           DISPLAY "W5"
           WRITE PREC FROM "EOPPH" AT END-OF-PAGE
               DISPLAY "PHRASE " FUNCTION EXCEPTION-STATUS END-WRITE
           CLOSE PRTF
           GOBACK.
END PROGRAM PB854EOP.
*>--- test
*> id: l1_write_from_space
*> rules: [GR-14.9.51.4-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.51.4 GR6 — WRITE record-name-1 FROM SPACE: one alphanumeric space, moved to an alphanumeric and a national record
      *> THE RULE: "The figurative constant SPACE when specified in the
      *>   WRITE statement references one alphanumeric space character."
      *>   cite.py --check 14.9.51.4 "The figurative constant SPACE when
      *>     specified in the WRITE statement references one
      *>     alphanumeric space character" -> OK §2023:14.9.51.4 GR6
      *> The only place SPACE can appear in a WRITE is literal-1 of the
      *> FROM phrase, and with the FILE phrase a figurative constant is
      *> forbidden (cite.py --check 14.9.51.3 "literal-1 shall be an
      *> alphanumeric, boolean, or national literal and shall not be a
      *> figurative constant" -> OK §2023:14.9.51.3 SR7b), so the rule's
      *> branch is exactly WRITE record-name-1 FROM SPACE, which GR5
      *> makes a MOVE:
      *>   cite.py --check 14.9.51.4 "The result of the execution of a
      *>     WRITE statement specifying record-name-1 and the FROM phrase
      *>     is equivalent to the execution of the following statements
      *>     in the order specified" -> OK §2023:14.9.51.4 5) (a) MOVE
      *>     literal-1 TO record-name-1; b) the WRITE without FROM)
      *>   cite.py --check 14.9.51.3 "If record-name-1 is specified,
      *>     identifier-1 or literal-1 shall be valid as a sending
      *>     operand in a MOVE statement specifying record-name-1 as the
      *>     receiving operand" -> OK §2023:14.9.51.3 SR6
      *>   cite.py --check 8.3.3.6.4 "the string of characters is
      *>     repeated character by character until the size of the
      *>     resultant string is greater than or equal to the number of
      *>     character positions in the associated data item"
      *>     -> OK §2023:8.3.3.6.4 GR2
      *>   cite.py --check 9.1.13.2 "I-O status = 00. The input-output
      *>     statement is successfully executed and no further
      *>     information is available concerning the input-output
      *>     operation" -> OK §2023:9.1.13.2 GR1
      *>   cite.py --check 14.9.25.4 "The category of figurative
      *>     constants when used in the MOVE statement depends on the
      *>     category of the receiving operand" -> OK §2023:14.9.25.4 GR7
      *>   cite.py --check 14.9.25.4 "Any necessary conversion from
      *>     alphanumeric character to national character representation
      *>     shall be performed, before any alignment" -> OK 14.9.25.4 6)
      *>   cite.py --check 14.9.25.4 "alignment and any necessary space
      *>     filling shall take place as defined in 14.6.8"
      *>     -> OK §2023:14.9.25.4 GR6a
      *> TWO RECORDS, TWO CATEGORIES. R1 is an alphanumeric group, so the
      *> one alphanumeric space fills all 8 positions (8.3.3.6.4 2)).
      *> NR is PIC N(4): GR6 overrides MOVE's Table 17 (which would make
      *> SPACE national against a national receiver) and the alphanumeric
      *> space is converted to national on the move (14.9.25.4 6)) and
      *> space-filled — both routes give four national spaces, and the
      *> WRITE is legal source under SR6 either way.
      *> The record area is loaded with Zs first, so a WRITE that skipped
      *> GR5 a)'s MOVE would write Zs, not spaces.
      *> DERIVATION of every .out line:
      *>   W1 00    WRITE R1 FROM W ("ABCDEFGH") succeeds
      *>   W2 00    WRITE R1 FROM SPACE succeeds
      *>   W3 00    WRITE NR FROM SPACE succeeds
      *>   R1 [ABCDEFGH] 00               first record read back
      *>   R2 [        ] [   ] [     ] 00 second record: 8 spaces, so
      *>                                  R1A (3) and R1B (5) are spaces
      *>   N1 [    ] 00                   national record: 4 spaces
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1W06SP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "L1W06SP.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT NF ASSIGN TO "L1W06SPN.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSN.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R1.
          05 R1A PIC X(3).
          05 R1B PIC X(5).
       FD NF.
       01 NR PIC N(4).
       WORKING-STORAGE SECTION.
       01 FS  PIC XX.
       01 FSN PIC XX.
       01 W   PIC X(8) VALUE "ABCDEFGH".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           WRITE R1 FROM W
           DISPLAY "W1 " FS
           MOVE "ZZZZZZZZ" TO R1
           WRITE R1 FROM SPACE
           DISPLAY "W2 " FS
           CLOSE F
           OPEN OUTPUT NF
           MOVE N"ZZZZ" TO NR
           WRITE NR FROM SPACE
           DISPLAY "W3 " FSN
           CLOSE NF
           OPEN INPUT F
           READ F AT END DISPLAY "EOF1" END-READ
           DISPLAY "R1 [" R1 "] " FS
           READ F AT END DISPLAY "EOF2" END-READ
           DISPLAY "R2 [" R1 "] [" R1A "] [" R1B "] " FS
           CLOSE F
           OPEN INPUT NF
           READ NF AT END DISPLAY "EOF3" END-READ
           DISPLAY "N1 [" NR "] " FSN
           CLOSE NF
           GOBACK.
END PROGRAM L1W06SP.
*>--- test
*> id: pb5579_write_file_same_record_area
*> rules: [GR-14.9.51.4-8]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB5579 - WRITE FILE ... FROM on a file in a SAME RECORD AREA clause. §2002:14.8.47.3 GR5 makes the statement
*> MOVE identifier-1 TO implicit-record-1 then WRITE implicit-record-1, "where implicit-record-1 refers to the record
*> area for file-name-1", and GR2 adds "The logical record is also available as a record of other files referenced in the
*> same SAME RECORD AREA clause as the associated output file" (cite.py --check, each OK). Files A and B share one record
*> area, so after WRITE FILE A FROM W6 the record of B is the six characters of W6: EXPECTED "RB=SAMEAR" (B is open for
*> input and nothing was read, so only the shared area can supply it). Each leg can fail: a release that leaves the
*> operand outside the area shows six spaces.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5579SA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT A ASSIGN TO "pb5579sa.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
    SELECT B ASSIGN TO "pb5579sb.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
I-O-CONTROL.
    SAME RECORD AREA FOR A B.
DATA DIVISION.
FILE SECTION.
FD A.
01 RA PIC X(6).
FD B.
01 RB PIC X(6).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 W6 PIC X(6) VALUE "SAMEAR".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT A.
    OPEN OUTPUT B.
    WRITE FILE A FROM W6.
    DISPLAY "A " FS.
    DISPLAY "RB=" RB.
    CLOSE A B.
    GOBACK.
END PROGRAM PB5579SA.
*>--- test
*> id: pb5579_write_file_exceptions
*> rules: [GR-14.9.51.4-8, GR-14.9.51.4-14, GR-14.9.51.4-3]
*> accept: [2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB5579 - the exception paths of WRITE FILE file-name-1 FROM { identifier-1 | literal-1 } (I11): the operand IS the
*> implicit record (§2023:14.9.51.4 GR8), so its own length decides the status.
*> §2023:14.9.51.4 GR14 "The number of bytes in the runtime representation of literal-1, the data item referenced by
*> identifier-1, or the record referenced by record-name-1 ... shall not be larger than the largest or smaller than the smallest
*> number of bytes allowed by the RECORD IS VARYING clause ... If this rule is violated, the execution of the WRITE statement is
*> unsuccessful and the I-O status in the write file connector is set to '44'": a RECORD VARYING FROM 5 TO 10 file takes a
*> 3-byte operand (44), a 12-byte operand (44) and a 7-byte literal (00). A file not open is status 48 (GR3), and its USE
*> AFTER STANDARD EXCEPTION procedure runs. A duplicate relative key is the invalid key condition ('22') and takes INVALID KEY.
*> A zero-length literal on a file whose minimum is 0 writes a length-0 record (GR14), and a boolean literal is written as its
*> character positions (§2023:13.18.24.4 GR2c: PIC 1(n)): "0101".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5579WX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT V ASSIGN TO "pb5579wv.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
    SELECT Z ASSIGN TO "pb5579wz.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
    SELECT R ASSIGN TO "pb5579wr.dat" ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM RELATIVE KEY IS RK FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD V RECORD VARYING FROM 5 TO 10 CHARACTERS.
FD Z RECORD VARYING FROM 0 TO 10 CHARACTERS.
FD R RECORD CONTAINS 4 CHARACTERS.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 RK PIC 9 VALUE 1.
01 W3 PIC X(3) VALUE "ABC".
01 W12 PIC X(12) VALUE "ABCDEFGHIJKL".
01 BUF PIC X(10).
PROCEDURE DIVISION.
DECLARATIVES.
CLOSED-USE SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON V.
CLOSED-PARA.
    DISPLAY "declarative " FS.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT V.
    WRITE FILE V FROM W3.
    DISPLAY "V3 " FS.
    WRITE FILE V FROM W12.
    DISPLAY "V12 " FS.
    WRITE FILE V FROM "SEVENCH".
    DISPLAY "V7 " FS.
    CLOSE V.
    WRITE FILE V FROM "SEVENCH".
    DISPLAY "CLOSED " FS.
    OPEN OUTPUT R.
    WRITE FILE R FROM "AAAA".
    WRITE FILE R FROM "BBBB"
        INVALID KEY DISPLAY "R dup " FS
        NOT INVALID KEY DISPLAY "R new " FS
    END-WRITE.
    CLOSE R.
    OPEN OUTPUT Z.
    WRITE FILE Z FROM "".
    DISPLAY "Z0 " FS.
    WRITE FILE Z FROM B"0101".
    DISPLAY "ZB " FS.
    CLOSE Z.
    OPEN INPUT Z.
    MOVE ALL "*" TO BUF.
    READ Z INTO BUF.
    DISPLAY "[" BUF "]".
    MOVE ALL "*" TO BUF.
    READ Z INTO BUF.
    DISPLAY "[" BUF "]".
    CLOSE Z.
    GOBACK.
END PROGRAM PB5579WX.
