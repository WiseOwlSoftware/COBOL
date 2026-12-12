      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_open_extend_position
      *> rules: [GR-9.1.13.5-1, GR-14.9.27.4-15, GR-14.9.51.4-17, GR-14.9.51.4-18, GR-14.9.51.4-30, GR-14.9.51.4-38]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.27.4 GR15 — "When the EXTEND phrase is specified,
      *> the OPEN statement positions the file immediately after the
      *> last logical record for that file. The last logical record for
      *> a sequential file is the last record written in the file. The
      *> last logical record for a relative file is the currently
      *> existing record with the highest relative record number. The
      *> last logical record for an indexed file is the currently
      *> existing record with the highest prime key value."
      *> One leg per sentence. §2023:14.9.27.3 SR2 confines EXTEND to
      *> sequential access mode, so every EXTEND connector below is
      *> ACCESS SEQUENTIAL.
      *> SEQUENTIAL. SEQ001, SEQ002 exist; the EXTEND session writes
      *> SEQ003, and the read-back order is 001, 002, 003 — the append
      *> landed AFTER the last record written, not at the front.
      *> RELATIVE. The file is seeded SPARSE — records at relative
      *> record numbers 1 and 4 — through a DYNAMIC connector, so
      *> "highest existing relative record number" (4) and "number of
      *> records" (2) differ. §2023:14.9.51.4 GR29a: in extend mode "the
      *> first record released after the OPEN is assigned a record
      *> number that is one greater than the highest relative record
      *> number existing in the physical file", moved into the RELATIVE
      *> KEY item — so RK must read 0005, not 0003. The read-back walks
      *> 1, 4, 5.
      *> INDEXED. K002 and K006 exist. §2023:14.9.51.4 GR38: under extend
      *> "the first record released … shall have a prime record key
      *> whose value is greater than the highest prime record key value
      *> existing in the physical file when it was opened", else the
      *> WRITE "is unsuccessful, the invalid key condition exists, and
      *> the I-O status … is set to '21'" (§2023:9.1.13.5 GR1). K008 is
      *> accepted; a SECOND extend session then offers K004 as its
      *> FIRST released record and is refused with '21', which is only
      *> possible if that OPEN positioned after K008 — the highest
      *> existing prime key — rather than at the beginning. The final
      *> walk shows the refused record never entered the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OPN15.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FQ ASSIGN TO "l1opn15q.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-Q.
           SELECT FRD ASSIGN TO "l1opn15r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RKD
               FILE STATUS IS ST-D.
           SELECT FRS ASSIGN TO "l1opn15r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RKS
               FILE STATUS IS ST-S.
           SELECT FXS ASSIGN TO "l1opn15x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-KEY
               FILE STATUS IS ST-X.
       DATA DIVISION.
       FILE SECTION.
       FD FQ.
       01 Q-REC PIC X(6).
       FD FRD.
       01 D-REC.
          05 D-VAL PIC X(6).
       FD FRS.
       01 S-REC.
          05 S-VAL PIC X(6).
       FD FXS.
       01 X-REC.
          05 X-KEY PIC X(4).
          05 X-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01 RKD  PIC 9(4).
       01 RKS  PIC 9(4).
       01 ST-Q PIC XX.
       01 ST-D PIC XX.
       01 ST-S PIC XX.
       01 ST-X PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ---- sequential ------------------------------------------
           OPEN OUTPUT FQ
           MOVE "SEQ001" TO Q-REC
           WRITE Q-REC
           MOVE "SEQ002" TO Q-REC
           WRITE Q-REC
           CLOSE FQ
           OPEN EXTEND FQ
           DISPLAY "QEXT=" ST-Q
           MOVE "SEQ003" TO Q-REC
           WRITE Q-REC
           DISPLAY "QW=" ST-Q
           CLOSE FQ
           OPEN INPUT FQ
           READ FQ AT END CONTINUE END-READ
           DISPLAY "Q1=" Q-REC
           READ FQ AT END CONTINUE END-READ
           DISPLAY "Q2=" Q-REC
           READ FQ AT END CONTINUE END-READ
           DISPLAY "Q3=" Q-REC
           READ FQ AT END CONTINUE END-READ
           DISPLAY "QE=" ST-Q
           CLOSE FQ
      *> ---- relative: seed a SPARSE file, then extend ------------
           OPEN OUTPUT FRD
           MOVE 1 TO RKD
           MOVE "REL001" TO D-VAL
           WRITE D-REC
           MOVE 4 TO RKD
           MOVE "REL004" TO D-VAL
           WRITE D-REC
           CLOSE FRD
           OPEN EXTEND FRS
           DISPLAY "REXT=" ST-S
           MOVE "REL005" TO S-VAL
           WRITE S-REC
           DISPLAY "RW=" ST-S " RK=" RKS
           CLOSE FRS
           OPEN INPUT FRD
           READ FRD NEXT AT END CONTINUE END-READ
           DISPLAY "D1=" RKD " " D-VAL
           READ FRD NEXT AT END CONTINUE END-READ
           DISPLAY "D2=" RKD " " D-VAL
           READ FRD NEXT AT END CONTINUE END-READ
           DISPLAY "D3=" RKD " " D-VAL
           CLOSE FRD
      *> ---- indexed ---------------------------------------------
           OPEN OUTPUT FXS
           MOVE "K002" TO X-KEY
           MOVE "V02" TO X-VAL
           WRITE X-REC
           MOVE "K006" TO X-KEY
           MOVE "V06" TO X-VAL
           WRITE X-REC
           CLOSE FXS
           OPEN EXTEND FXS
           DISPLAY "XEXT=" ST-X
           MOVE "K008" TO X-KEY
           MOVE "V08" TO X-VAL
           WRITE X-REC
           DISPLAY "XW1=" ST-X
           CLOSE FXS
           OPEN EXTEND FXS
           DISPLAY "XEXT2=" ST-X
           MOVE "K004" TO X-KEY
           MOVE "V04" TO X-VAL
           WRITE X-REC
           DISPLAY "XW2=" ST-X
           CLOSE FXS
           OPEN INPUT FXS
           READ FXS AT END CONTINUE END-READ
           DISPLAY "X1=" X-KEY
           READ FXS AT END CONTINUE END-READ
           DISPLAY "X2=" X-KEY
           READ FXS AT END CONTINUE END-READ
           DISPLAY "X3=" X-KEY
           READ FXS AT END CONTINUE END-READ
           DISPLAY "XE=" ST-X
           CLOSE FXS
           GOBACK.
       END PROGRAM L1OPN15.
      *>--- test
      *> id: pb344_use_mode_invalid_key_2023
      *> rules: [GR-9.1.13.5-2, GR-9.1.13.5-3, GR-14.9.30.4-28, GR-14.9.49.4-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB344 — the ISO edition the compilation targets reaches the file connectors and the
      *> generated USE-declarative selector.  Until PB344 no edition reached either, so the 2023 rules
      *> were served to --std 85, 2002 and 2014 as well.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.49.4 GR6 — the declarative runs on unsuccessful execution "unless an AT END or INVALID KEY
      *>    phrase takes precedence"; b)–e) scope it by OPEN MODE ("for any file open in the input mode or in
      *>    the process of being opened in the input mode", and its OUTPUT / I-O / EXTEND siblings).  (C1..C5)
      *>  14.9.49.4 GR5 — a declarative naming the FILE takes precedence over an open-mode one.        (C3)
      *>  14.9.30.4 GR28 — "If the file position indicator indicates that an optional input file is not
      *>    present, the invalid key condition exists ... (See 9.1.14, Invalid key condition.)"        (C4, C5)
      *>  9.1.13.5 item 3 b) — that condition's status is '23'.                                       (C4, C5)
      *>  14.9.27.4 GR13 — OPEN INPUT of an absent OPTIONAL file succeeds; 9.1.13.1 makes it '05'.     (C4, C5)
      *>  14.9.51.4 — a WRITE whose record key duplicates an existing one is the invalid key condition,
      *>    status '22' (9.1.13.5 item 2 b)).                                                    (C1, C2, C3)
      *>
      *> EDITIONS - C1..C5 ARE IDENTICAL AT 85, 2002, 2014 AND 2023, and that is the DETERMINATION this
      *> program pins (kb/Work PB344).  Annex E.2 item 19 a) reads "INVALID KEY processing.  If an INVALID KEY
      *> phrase is not specified and an invalid key condition occurs, any declarative that specified INPUT,
      *> OUTPUT, I-O, or EXTEND would not have been executed.  It will now be executed", which read as a
      *> behaviour change would make C1 and C4 edition-dependent.  It is not one.  Annex E is INFORMATIVE,
      *> E.1 scopes it to "a list of the substantive changes between the previous COBOL standard and this
      *> Working Draft International Standard" - ONE prior edition - and item 19's own justification says the
      *> previous standard "was not clear or missing processing of some I-O exceptions", the sub-item adding
      *> "This appears to be an error in previous COBOL standards".  A silence is not a prohibition, and its
      *> sibling item 19 b) is refuted outright for 1985 by that edition's validation suite (NIST CCVS
      *> SQ122A/SQ136A/SQ137A/SQ138A/SQ148A); nothing distinguishes the two halves' evidence.  GR6's
      *> open-mode tier is therefore edition-invariant - C3's file-name precedence (GR5) and C2/C5's written
      *> INVALID KEY phrase were already so - and all four copies expect the same lines.
      *> VERSION_CHANGE_REFERENCE row 25.
      *>
      *> A DECLARATIVE RUNS BEFORE THE STATEMENT'S OWN PHRASES AND BEFORE THE NEXT STATEMENT (GR6 — after the
      *> I-O status is set, 9.1.13.1), so each "DECL-" line precedes the status line of the case that raised it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB344K23.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb344k23f.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "pb344k23g.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS G-K
               FILE STATUS IS G-ST.
           SELECT OPTIONAL OPTI ASSIGN TO "pb344k23i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS OI-K
               FILE STATUS IS OI-ST.
           SELECT OPTIONAL OPTR ASSIGN TO "pb344k23r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS OR-K
               FILE STATUS IS OR-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC.
          05 F-K PIC X(4).
          05 F-V PIC X(6).
       FD G.
       01 G-REC.
          05 G-K PIC X(4).
          05 G-V PIC X(6).
       FD OPTI.
       01 OI-REC.
          05 OI-K PIC X(4).
          05 OI-V PIC X(6).
       FD OPTR.
       01 OR-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       01 G-ST PIC XX.
       01 OI-ST PIC XX.
       01 OR-ST PIC XX.
       01 OR-K PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IO SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I-O.
       D-IO-P.
           DISPLAY "DECL-IO".
       D-IN SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-IN-P.
           DISPLAY "DECL-IN".
       D-FILE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON G.
       D-FILE-P.
           DISPLAY "DECL-FILE".
       END DECLARATIVES.
       MAIN SECTION.
       M-SEED.
           OPEN OUTPUT F
           MOVE "K001" TO F-K MOVE "AAAAAA" TO F-V WRITE F-REC
           CLOSE F
           OPEN OUTPUT G
           MOVE "K001" TO G-K MOVE "AAAAAA" TO G-V WRITE G-REC
           CLOSE G.
       M-C1.
      *> C1 — an invalid key condition with NO INVALID KEY phrase, on a file open I-O: the open-mode tier.
           OPEN I-O F
           MOVE "K001" TO F-K MOVE "BBBBBB" TO F-V
           WRITE F-REC
           DISPLAY "C1=" F-ST.
       M-C2.
      *> C2 — the same condition WITH the phrase: GR6's "unless an INVALID KEY phrase takes precedence".
           MOVE "K001" TO F-K MOVE "CCCCCC" TO F-V
           WRITE F-REC
               INVALID KEY DISPLAY "C2=INVKEY|" F-ST
           END-WRITE
           CLOSE F.
       M-C3.
      *> C3 — the FILE-NAME-scoped declarative (GR5), which Annex E.2 item 19 a) does not touch.
           OPEN I-O G
           MOVE "K001" TO G-K MOVE "BBBBBB" TO G-V
           WRITE G-REC
           DISPLAY "C3=" G-ST
           CLOSE G.
       M-C4.
      *> C4 — GR28 on the INDEXED organization: an absent OPTIONAL file opened INPUT, random READ, no phrase.
           OPEN INPUT OPTI
           DISPLAY "C4OPEN=" OI-ST
           MOVE "K001" TO OI-K
           READ OPTI
           DISPLAY "C4=" OI-ST
           CLOSE OPTI.
       M-C5.
      *> C5 — GR28 on the RELATIVE organization, with the phrase written.
           OPEN INPUT OPTR
           DISPLAY "C5OPEN=" OR-ST
           MOVE 1 TO OR-K
           READ OPTR
               INVALID KEY DISPLAY "C5=INVKEY|" OR-ST
           END-READ
           CLOSE OPTR
           EXIT PROGRAM.
       END PROGRAM PB344K23.
      *>--- test
      *> id: l1_start_indexed_invalid_key
      *> rules: [GR-9.1.13.5-3, GR-14.9.41.4-17]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.41.4 GR17e.2 (INDEXED FILES) — "If the comparison
      *> is not satisfied by any record in the file, the invalid key
      *> condition exists and the execution of the START statement is
      *> unsuccessful." (The identical sentence is GR9 c) for RELATIVE
      *> files; this program exercises the INDEXED arm.)
      *> Two shapes of "not satisfied by any record", plus a control.
      *>   S1  CONTROL — the comparison IS satisfiable, so the START
      *>       succeeds, the NOT INVALID KEY imperative runs (§2023:9.1.14),
      *>       the status is '00', and the following READ NEXT delivers
      *>       the record the START positioned at (§2023:14.9.30.4 GR21 d1).
      *>       Without this line the two invalid-key legs could pass by
      *>       a START that always fails.
      *>   S2  A relation no record can satisfy: KEY > "ZZZ999" over
      *>       AAA100 / BBB200 / CCC300. The INVALID KEY imperative is
      *>       taken. The value: §2023:9.1.13.5 lists the whole invalid-key
      *>       family — '21' is an indexed WRITE/REWRITE sequence
      *>       error, '22' a duplicate key created by a WRITE or
      *>       REWRITE, '24' a WRITE outside the file's boundaries —
      *>       and none of the three can arise from a START, so '23' is
      *>       the only applicable value and §2023:9.1.13.1's "if more than
      *>       one value applies" tie-break is never reached. The
      *>       standard states '23' outright for every START
      *>       invalid-key leg it spells out (GR14, GR18, GR19, GR20,
      *>       GR21).
      *>   S2R "the execution of the START statement is unsuccessful"
      *>       has a consequence in GR7 — "the file position indicator
      *>       is set to indicate that no valid record position has
      *>       been established" — so the next sequential READ is '46'
      *>       (§2023:9.1.13.7 GR6a, "The preceding START statement …
      *>       was unsuccessful"), NOT the at end '10'.
      *>   S3  The other shape: an EMPTY indexed file, where no record
      *>       exists to satisfy any comparison. Same condition, '23'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1STR17.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "l1str17x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               FILE STATUS IS ST-X.
           SELECT FE ASSIGN TO "l1str17e.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS E-KEY
               FILE STATUS IS ST-E.
       DATA DIVISION.
       FILE SECTION.
       FD FX.
       01 X-REC.
          05 X-KEY PIC X(6).
          05 X-VAL PIC X(4).
       FD FE.
       01 E-REC.
          05 E-KEY PIC X(2).
          05 E-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST-X PIC XX.
       01 ST-E PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FX
           MOVE "AAA100" TO X-KEY
           MOVE "VAAA" TO X-VAL
           WRITE X-REC
           MOVE "BBB200" TO X-KEY
           MOVE "VBBB" TO X-VAL
           WRITE X-REC
           MOVE "CCC300" TO X-KEY
           MOVE "VCCC" TO X-VAL
           WRITE X-REC
           CLOSE FX
      *> An indexed file with no records at all.
           OPEN OUTPUT FE
           CLOSE FE
      *> ---- control: a satisfiable comparison -------------------
           OPEN INPUT FX
           MOVE "AAA100" TO X-KEY
           START FX KEY IS >= X-KEY
               INVALID KEY DISPLAY "S1INV=YES"
               NOT INVALID KEY DISPLAY "S1INV=NO"
           END-START
           DISPLAY "S1=" ST-X
           READ FX NEXT AT END CONTINUE END-READ
           DISPLAY "S1K=" X-KEY
      *> ---- no record satisfies the relation --------------------
           MOVE "ZZZ999" TO X-KEY
           START FX KEY IS > X-KEY
               INVALID KEY DISPLAY "S2INV=YES"
               NOT INVALID KEY DISPLAY "S2INV=NO"
           END-START
           DISPLAY "S2=" ST-X
           READ FX NEXT AT END CONTINUE END-READ
           DISPLAY "S2R=" ST-X
           CLOSE FX
      *> ---- no record exists at all -----------------------------
           OPEN INPUT FE
           DISPLAY "EOPEN=" ST-E
           MOVE "AA" TO E-KEY
           START FE KEY IS >= E-KEY
               INVALID KEY DISPLAY "S3INV=YES"
               NOT INVALID KEY DISPLAY "S3INV=NO"
           END-START
           DISPLAY "S3=" ST-E
           CLOSE FE
           GOBACK.
       END PROGRAM L1STR17.
      *>--- test
      *> id: pb352_start_sequential_first_last
      *> rules: [GR-9.1.13.5-3, SR-14.9.41.3-1, SR-14.9.41.3-2, GR-14.9.41.4-1, GR-14.9.41.4-2, GR-14.9.41.4-4, GR-14.9.41.4-5, GR-14.9.41.4-6, GR-14.9.41.4-7, GR-14.9.41.4-20, GR-14.9.41.4-21]
      *> accept: [2002]
      *> portable: unverified
      *> constructs: [start-first-last-2002]
      *>---
      *> ISO 1989:2023 §2023:14.9.41 START on SEQUENTIAL organization — the
      *> arm the standard REQUIRES and this compiler refused until
      *> kb/Work PB352. §2023:14.9.41.3 SR2: "If the organization of the file
      *> referenced by file-name-1 is sequential, either the FIRST or
      *> the LAST phrase shall be specified" — so START is not merely
      *> permitted here, FIRST/LAST is the ONLY form it can take.
      *> The values below are read off the SEQUENTIAL FILES general
      *> rules, not off a run:
      *>   GR20  FIRST — "the file position indicator is set to 1 if
      *>         records exist in the physical file. If no records
      *>         exist in the file, or the physical file does not
      *>         support the ability to position at the first record,
      *>         the I-O status value … is set to '23', the invalid key
      *>         condition exists, and the execution of the START
      *>         statement is unsuccessful."
      *>   GR21  LAST — the twin, at "the record number of the last
      *>         existing logical record in the physical file".
      *>   GR2   "The execution of the START statement does not alter
      *>         either the content of the record area …" — AREA= below
      *>         prints the value MOVEd in before the START, unchanged.
      *>   GR1   the open mode shall be input or I-O; Table 20's blank
      *>         Output/Extend cells are §2023:9.1.13.7 GR7's '47', and
      *>         neither INVALID nor NOT INVALID runs for a '4x'
      *>         (§2023:9.1.14 keys the two branches on the invalid key
      *>         condition and on successful completion).
      *>   GR5   an OPTIONAL input file that is not present raises the
      *>         invalid key condition — §2023:9.1.13.5 item 3 b)'s '23'.
      *>   GR7   after an unsuccessful START "the file position
      *>         indicator is set to indicate that no valid record
      *>         position has been established", which §2023:9.1.13.7 item
      *>         6 a) reads back as '46' on the next sequential READ.
      *> The record the next READ delivers is §2023:14.9.30.4 GR21's own
      *> sequential arm b): "If the file position indicator was
      *> established by a prior successful OPEN or START statement, the
      *> first existing record that is selected is made available" —
      *> INCLUSIVE positioning, so START FIRST + READ yields record 1
      *> and START LAST + READ yields the last record.
      *> §2023:9.1.7.2's RECORD-sequential type is walked here. The
      *> LINE-sequential type is the same two rules over a different
      *> framing, and is walked by
      *> 2023/pb352_start_sequential_first_last_line: ORGANIZATION IS
      *> LINE SEQUENTIAL is a COBOL-2023 introduction (kb/Work PB688)
      *> while THIS program exists to pin START FIRST/LAST at the
      *> OLDEST edition that has it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P352SQFL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "p352sqfl.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-Q.
           SELECT EMF ASSIGN TO "p352sqfe.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-E.
           SELECT OPTIONAL OPF ASSIGN TO "p352sqfo.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-O.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(5).
       FD EMF.
       01 EM-REC PIC X(4).
       FD OPF.
       01 OP-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST-Q PIC XX.
       01 ST-E PIC XX.
       01 ST-O PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ---- a record-sequential file with three records -------------
           OPEN OUTPUT SQF
           MOVE "AAA-1" TO SQ-REC
           WRITE SQ-REC
           MOVE "BBB-2" TO SQ-REC
           WRITE SQ-REC
           MOVE "CCC-3" TO SQ-REC
           WRITE SQ-REC
      *> Table 20's blank START x Output cell (GR1) -> '47', and no
      *> INVALID / NOT INVALID branch runs.
           START SQF FIRST
               INVALID KEY DISPLAY "W-INV"
               NOT INVALID KEY DISPLAY "W-OK"
           END-START
           DISPLAY "WOUT=" ST-Q
           CLOSE SQF
           OPEN INPUT SQF
           DISPLAY "OPEN=" ST-Q
           READ SQF AT END CONTINUE END-READ
           DISPLAY "R1=" SQ-REC
           MOVE "XXXXX" TO SQ-REC
           START SQF FIRST
               INVALID KEY DISPLAY "F-INV"
               NOT INVALID KEY DISPLAY "F-OK"
           END-START
           DISPLAY "SF=" ST-Q
           DISPLAY "AREA=" SQ-REC
           READ SQF AT END CONTINUE END-READ
           DISPLAY "R2=" SQ-REC
           START SQF LAST
               INVALID KEY DISPLAY "L-INV"
               NOT INVALID KEY DISPLAY "L-OK"
           END-START
           DISPLAY "SL=" ST-Q
           READ SQF AT END CONTINUE END-READ
           DISPLAY "R3=" SQ-REC
           READ SQF AT END CONTINUE END-READ
           DISPLAY "R4=" ST-Q
           CLOSE SQF
      *> ---- a file with no records at all (GR20/GR21 second arm) ----
           OPEN OUTPUT EMF
           CLOSE EMF
           OPEN INPUT EMF
           DISPLAY "EOPEN=" ST-E
           START EMF FIRST
               INVALID KEY DISPLAY "EF-INV"
               NOT INVALID KEY DISPLAY "EF-OK"
           END-START
           DISPLAY "EF=" ST-E
      *> GR7 -> §2023:9.1.13.7 item 6 a): the next sequential READ is '46'.
           READ EMF AT END CONTINUE END-READ
           DISPLAY "ER=" ST-E
           START EMF LAST
               INVALID KEY DISPLAY "EL-INV"
               NOT INVALID KEY DISPLAY "EL-OK"
           END-START
           DISPLAY "EL=" ST-E
           CLOSE EMF
      *> ---- an OPTIONAL file that is not present (GR5) --------------
           OPEN INPUT OPF
           DISPLAY "OOPEN=" ST-O
           START OPF FIRST
               INVALID KEY DISPLAY "OF-INV"
               NOT INVALID KEY DISPLAY "OF-OK"
           END-START
           DISPLAY "OF=" ST-O
           CLOSE OPF
           GOBACK.
       END PROGRAM P352SQFL.
      *>--- test
      *> id: pb1192_relative_write_implementor_boundary_85
      *> rules: [GR-9.1.13.5-4, GR-14.9.51.4-29, GR-14.9.51.4-33, DOC-A.1-107]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1192IB.
      *> kb/Work PB6903: NOT PORTABLE. This is the WiseOwl-only half of kb/Work PB1192's test; the portable half is
      *> pb1192_relative_write_boundary_85. §1985:VIII.1.3.4 (I-O Status = 24, cite.py --check) says "The implementor
      *> specifies the manner in which these boundaries are defined", and §2002:9.1.12.4 GR4 (cite.py --check) states
      *> the same condition, so which record number lies beyond the externally-defined boundaries is the implementor's. K600M
      *> and K3E9 below name numbers that are inside or beyond them only where the highest relative record number is
      *> WiseOwl's 2 147 483 647: a processor whose file reaches 3 000 000 000 answers '00' there (GnuCOBOL 3.2.0
      *> measured the same boundary class on pb5125: ABOVE=00, a multi-GiB file), and one whose file does not reach
      *> 600 000 000 answers '24' there. Neither departs from the text. No portable program names a record number every
      *> conforming implementation accepts or every one refuses, so the second compiler never runs this test; WiseOwl
      *> does, and its boundary witnesses stay here (the sibling pb5125_relative_write_key_range tests are withdrawn
      *> from the portable suite for the same reason, kb/Work PB6900).
      *>
      *> ISO/IEC 1989:2023 §2023:9.1.13.5 GR4 and §2023:14.9.51.4 GR29b /
      *> GR33 b) — the externally-defined boundary of a RELATIVE file,
      *> tested AT THE WRITE (kb/Work PB1192).
      *>
      *> §2023:9.1.13.5 GR4: "I-O status = 24. An attempt is made to write
      *> outside the externally-defined boundaries of a physical
      *> relative or indexed file. The implementor specifies the
      *> manner in which these boundaries are defined."
      *> §2023:14.9.51.4 GR33b: "When an attempt is made to write outside
      *> the externally defined boundaries of the file, the I-O status
      *> associated with the write file connector is set to '24'."
      *> GR29 b) of 2023 (and 2014) adds: "If the relative key data item contains a
      *> value that is less than 1 or greater than the highest relative
      *> record number permitted for the file, the execution of the WRITE
      *> statement is unsuccessful, and the I O status for the write
      *> file connector is set to '34'." That sentence is new in 2014
      *> (kb/Work PB5125): this COBOL-85 test takes the invalid key
      *> condition '24' for the same attempt (§1985:VIII.1.3.4 GRL2.3c,
      *> §1985:VIII.1.3.5); pb5125_relative_write_key_range witnesses 34.
      *> GR15: "If the execution of a WRITE statement is unsuccessful,
      *> the write operation does not take place, the content of the
      *> record area is unaffected".
      *>
      *> The implementor's determination (docs/CONFORMANCE.md
      *> DOC-A.1-107, kb/Work PB3333): the boundary of a relative file
      *> is the host file system's maximum file size, capped at 2^32
      *> pages of 4 096 bytes; an empty slot costs nothing (a record
      *> is one entry of a B+ tree keyed by its number); the highest
      *> relative record number permitted is 2 147 483 647.
      *>
      *> Why each leg can fail:
      *>  K600M - RRN 600 000 000 is inside the key's range and costs
      *>          one leaf entry: '00' and the NOT INVALID KEY branch.
      *>          The whole-store format answered '24' here (its image
      *>          counted a tag per empty slot, about 2.4 GB), and the
      *>          defect before it wrote '00' and failed at CLOSE.
      *>  K5    - an in-bounds key: '00', NOT INVALID KEY.
      *>  CLOSE1- the store holds TWO records; nothing is owed at the
      *>          CLOSE but the promotion of what the WRITEs wrote.
      *>  K3E9  - RRN 3 000 000 000 is above the highest permitted
      *>          number, so past the boundary the implementor defines:
      *>          '24', the invalid key condition, and the INVALID KEY
      *>          branch runs (GR33 b); below 2014, GR29 b)'s '34' is
      *>          not a rule). The CLOSE that follows completes normally.
      *>  READ1-3 - GR15's "does not take place": the file holds RRN 5
      *>          and RRN 600 000 000 in ascending order, then the
      *>          at-end '10'; a released 3E9 record would be read
      *>          instead. RVR still holds FIVE after K3E9 (record area
      *>          unaffected) and is overwritten by the READ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RV ASSIGN TO "pb1192ib.dat"
               ORGANIZATION RELATIVE ACCESS DYNAMIC
               RELATIVE KEY RK FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD RV.
       01 RVR PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9(18).
       01 BR PIC X(7).
       01  RK-E PIC ZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RV.
           MOVE 600000000 TO RK.
           MOVE "BIG " TO RVR.
           MOVE "NONE" TO BR.
           WRITE RVR INVALID KEY MOVE "INVALID" TO BR
               NOT INVALID KEY MOVE "VALID" TO BR
           END-WRITE.
           DISPLAY "K600M=" FS " " BR.
           MOVE 5 TO RK.
           MOVE "FIVE" TO RVR.
           MOVE "NONE" TO BR.
           WRITE RVR INVALID KEY MOVE "INVALID" TO BR
               NOT INVALID KEY MOVE "VALID" TO BR
           END-WRITE.
           DISPLAY "K5=" FS " " BR.
           CLOSE RV.
           DISPLAY "CLOSE1=" FS.
           OPEN I-O RV.
           MOVE 3000000000 TO RK.
           MOVE "NONE" TO BR.
           WRITE RVR INVALID KEY MOVE "INVALID" TO BR
               NOT INVALID KEY MOVE "VALID" TO BR
           END-WRITE.
           DISPLAY "K3E9=" FS " " BR " " RVR.
           CLOSE RV.
           DISPLAY "CLOSE2=" FS.
           OPEN INPUT RV.
           MOVE SPACES TO RVR.
           READ RV NEXT RECORD AT END DISPLAY "READ1 AT END".
           MOVE RK TO RK-E
           DISPLAY "READ1=" FS " " RK-E " " RVR.
           READ RV NEXT RECORD AT END DISPLAY "READ2 AT END".
           MOVE RK TO RK-E
           DISPLAY "READ2=" FS " " RK-E " " RVR.
           READ RV NEXT RECORD AT END DISPLAY "READ3 AT END".
           DISPLAY "READ3=" FS.
           CLOSE RV.
           EXIT PROGRAM.
       END PROGRAM PB1192IB.
