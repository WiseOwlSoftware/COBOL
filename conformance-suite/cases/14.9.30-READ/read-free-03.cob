*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb340-advancing-on-lock-keyed-85
*> rules: [GR-14.9.30.4-22]
*> portable: unverified
*>---
      *> The record-lock phrases of the READ statement are a COBOL-2002
      *> introduction, so READ ... ADVANCING ON LOCK is rejected at --std 85
      *> (COBOL0900, construct record-lock-phrase-2002).
      *> This is the KEYED arm of that gate: VersionConformancePass fires on
      *> BoundKeyedRead.AdvancingOnLock. The gate has always existed but nothing
      *> exercised it - the version-matrix row for the family writes
      *> READ ... WITH LOCK - and while the phrase was DROPPED at emission
      *> (kb/Work PB340) a green edition gate was the only sign of support the
      *> construct had.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB340N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb340n1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(5).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F.
           READ F NEXT ADVANCING ON LOCK
               AT END CONTINUE
           END-READ.
           CLOSE F.
           STOP RUN.
*>--- test
*> id: pb340-advancing-on-lock-sequential-85
*> rules: [GR-14.9.30.4-22]
*> portable: unverified
*>---
      *> The SEQUENTIAL-ORGANIZATION arm of the same COBOL-2002 gate
      *> (COBOL0900, construct record-lock-phrase-2002):
      *> VersionConformancePass fires on BoundRead.AdvancingOnLock. Two arms,
      *> one construct - the twin of pb340-advancing-on-lock-keyed-85, so a
      *> future edit that reaches only one of them is caught (kb/Work PB340).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB340N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb340n2.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F.
           READ F NEXT ADVANCING ON LOCK
               AT END CONTINUE
           END-READ.
           CLOSE F.
           STOP RUN.
*>--- test
*> id: pb344_use_mode_invalid_key_2002
*> rules: [GR-14.9.30.4-28]
*> accept: [2002]
*> portable: unverified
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
       PROGRAM-ID. PB344K02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb344k02f.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "pb344k02g.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS G-K
               FILE STATUS IS G-ST.
           SELECT OPTIONAL OPTI ASSIGN TO "pb344k02i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS OI-K
               FILE STATUS IS OI-ST.
           SELECT OPTIONAL OPTR ASSIGN TO "pb344k02r.dat"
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
           GOBACK.
END PROGRAM PB344K02.
*>--- test
*> id: pb344_use_mode_invalid_key_2014
*> rules: [GR-14.9.30.4-28]
*> accept: [2014]
*> portable: unverified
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
       PROGRAM-ID. PB344K14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb344k14f.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "pb344k14g.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS G-K
               FILE STATUS IS G-ST.
           SELECT OPTIONAL OPTI ASSIGN TO "pb344k14i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS OI-K
               FILE STATUS IS OI-ST.
           SELECT OPTIONAL OPTR ASSIGN TO "pb344k14r.dat"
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
           GOBACK.
END PROGRAM PB344K14.
*>--- test
*> id: pb346_read_retry_record_conflict_2014
*> rules: [GR-14.9.30.4-9]
*> accept: [2014]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB346RT4.
      *> kb/Work PB346 — §2023:14.9.30.4 GR9 bound to §2023:14.7.9, on the RECORD
      *> OPERATION conflict class, through BOTH READ formats.
      *>
      *> GR9: "If the RETRY phrase is specified, additional attempts may be
      *> made to read the record as specified in the rules in 14.7.9, RETRY
      *> phrase. If the RETRY phrase is not specified or the record is not
      *> successfully accessed as specified by the RETRY phrase, the record
      *> operation conflict condition exists. The I-O status is set in
      *> accordance with the rules for the RETRY phrase."
      *>
      *> Every holder here is a file connector of the EXECUTING run unit, and
      *> a connector cannot release a lock while another statement of the same
      *> run unit is executing, so every retry form exhausts. What differs is
      *> WHERE each form lands, and the four answers are four different rules:
      *>
      *>   no phrase        14.7.9.3 GR4 a) -> 9.1.13.8 item 1 = '51'
      *>   0 / -3 TIMES     GR4 a) ("arithmetic-expression-1 ... negative or
      *>                    zero")                                     = '51'
      *>   2 TIMES          GR4 b) -> GR1, count exhausts -> the clause's
      *>                    closing paragraph -> 9.1.13              = '51'
      *>   0 / -5 SECONDS   GR4 a) ("arithmetic-expression-2 ... negative or
      *>                    zero")                                     = '51'
      *>   30 SECONDS       GR4 b) -> GR2. The implementor "shall specify the
      *>                    maximum meaningful value of arithmetic-
      *>                    expression-2"; WiseOwl COBOL defines it as ZERO
      *>                    (Annex A.1 item 166, docs/CONFORMANCE.md §7), so
      *>                    the timeout temporary holds a zero-length period,
      *>                    no attempt is made in it, and the closing
      *>                    paragraph lands the same             = '51'
      *>   FOREVER          GR4 b) -> GR3, "until the input-output operation
      *>                    has been completed" — which here never happens, so
      *>                    it is the deadlock 9.1.13.8 item 2 leaves the
      *>                    implementor to detect (A.1 item 109)      = '52'
      *>
      *> The 0-SECONDS / 30-SECONDS PAIR is the point: they agree, and they
      *> agree with 0 TIMES. 2023/pb142_retry_conflict_class_ec pins the same
      *> pair on the FILE SHARING class ('62'); nothing pinned it on the
      *> RECORD class, and nothing passed a RETRY phrase to a READ at all.
      *> The SECONDS amounts are DATA ITEMS, not literals, so GR4 a)'s "result
      *> of the evaluation" is a genuine runtime evaluation.
      *>
      *> THE COBOL-2014 TWIN of 2023/pb346_read_retry_record_conflict, byte
      *> for byte the same expectations: Annex E lists no change to 14.7.9
      *> or to 14.9.30.4 GR9 between the two editions, so the inventory row
      *> GR-14.9.30.4-9 claims both and both are evidenced. (The RETRY
      *> phrase is a COBOL-2002 introduction; its gating diagnostic below
      *> 2002 is COBOL0900, pinned by negative/retry_below_2002.)
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> Format 2 (ACCESS MODE RANDOM) — the keyed post-read governance path.
           SELECT RA ASSIGN TO "pb346rt4-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RA-RRN
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS RA-ST.
           SELECT RB ASSIGN TO "pb346rt4-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RB-RRN
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS RB-ST.
      *> Format 1 (ACCESS MODE SEQUENTIAL) — the pre-read conflict leg.
           SELECT SA ASSIGN TO "pb346rt4-s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS SA-ST.
           SELECT SB ASSIGN TO "pb346rt4-s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS SB-ST.
       DATA DIVISION.
       FILE SECTION.
       FD RA.
       01 RA-REC PIC X(5).
       FD RB.
       01 RB-REC PIC X(5).
       FD SA.
       01 SA-REC PIC X(5).
       FD SB.
       01 SB-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 RA-RRN   PIC 9(4).
       01 RB-RRN   PIC 9(4).
       01 RA-ST    PIC XX.
       01 RB-ST    PIC XX.
       01 SA-ST    PIC XX.
       01 SB-ST    PIC XX.
       01 ZERO-N   PIC S9(4) VALUE 0.
       01 NEG-N    PIC S9(4) VALUE -3.
       01 POS-N    PIC S9(4) VALUE 2.
       01 ZERO-SEC PIC S9(4) VALUE 0.
       01 NEG-SEC  PIC S9(4) VALUE -5.
       01 POS-SEC  PIC S9(4) VALUE 30.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM SEED-FILES
      *> ── Format 2: RA locks RRN 1, RB reads it under each retry form. ──
           OPEN I-O RA
           OPEN I-O RB
           MOVE 1 TO RA-RRN
           READ RA WITH LOCK
               INVALID KEY DISPLAY "R2-SEED-INVALID"
           END-READ
           DISPLAY "R2LOCK=" RA-ST
           MOVE 1 TO RB-RRN
           READ RB INVALID KEY CONTINUE END-READ
           DISPLAY "R2NONE=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY ZERO-N TIMES INVALID KEY CONTINUE END-READ
           DISPLAY "R2T0=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY NEG-N TIMES INVALID KEY CONTINUE END-READ
           DISPLAY "R2TNEG=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY POS-N TIMES INVALID KEY CONTINUE END-READ
           DISPLAY "R2T2=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY FOR ZERO-SEC SECONDS
               INVALID KEY CONTINUE
           END-READ
           DISPLAY "R2S0=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY FOR NEG-SEC SECONDS
               INVALID KEY CONTINUE
           END-READ
           DISPLAY "R2SNEG=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY FOR POS-SEC SECONDS
               INVALID KEY CONTINUE
           END-READ
           DISPLAY "R2S30=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY FOREVER INVALID KEY CONTINUE END-READ
           DISPLAY "R2FVR=" RB-ST
      *> §2023:14.9.47.4 GR1 — once RA releases, the same READ succeeds: the
      *> conflict was the lock, not a wedged connector.
           UNLOCK RA RECORDS
           MOVE 1 TO RB-RRN
           READ RB INVALID KEY CONTINUE END-READ
           DISPLAY "R2FREE=" RB-ST " " RB-REC
           CLOSE RA
           CLOSE RB
      *> ── Format 1: SA locks ordinal 1, SB reads it under each form. ──
           OPEN INPUT SA
           OPEN INPUT SB
           READ SA NEXT RECORD WITH LOCK
               AT END DISPLAY "S1-SEED-EOF"
           END-READ
           DISPLAY "S1LOCK=" SA-ST
           READ SB NEXT RECORD AT END CONTINUE END-READ
           DISPLAY "S1NONE=" SB-ST
           READ SB NEXT RECORD RETRY ZERO-N TIMES
               AT END CONTINUE
           END-READ
           DISPLAY "S1T0=" SB-ST
           READ SB NEXT RECORD RETRY POS-N TIMES
               AT END CONTINUE
           END-READ
           DISPLAY "S1T2=" SB-ST
           READ SB NEXT RECORD RETRY FOR ZERO-SEC SECONDS
               AT END CONTINUE
           END-READ
           DISPLAY "S1S0=" SB-ST
           READ SB NEXT RECORD RETRY FOR NEG-SEC SECONDS
               AT END CONTINUE
           END-READ
           DISPLAY "S1SNEG=" SB-ST
           READ SB NEXT RECORD RETRY FOR POS-SEC SECONDS
               AT END CONTINUE
           END-READ
           DISPLAY "S1S30=" SB-ST
           READ SB NEXT RECORD RETRY FOREVER
               AT END CONTINUE
           END-READ
           DISPLAY "S1FVR=" SB-ST
      *> §2023:14.9.30.4 GR10a — every conflict above left the file position
      *> indicator unchanged, so once the lock is gone SB still reads
      *> ordinal 1, not ordinal 2.
           UNLOCK SA RECORDS
           READ SB NEXT RECORD AT END CONTINUE END-READ
           DISPLAY "S1FREE=" SB-ST " " SB-REC
           CLOSE SA
           CLOSE SB
           GOBACK.
       SEED-FILES.
           OPEN OUTPUT RA
           MOVE 1 TO RA-RRN
           MOVE "RREC1" TO RA-REC
           WRITE RA-REC
           MOVE 2 TO RA-RRN
           MOVE "RREC2" TO RA-REC
           WRITE RA-REC
           CLOSE RA
           OPEN OUTPUT SA
           MOVE "SREC1" TO SA-REC
           WRITE SA-REC
           MOVE "SREC2" TO SA-REC
           WRITE SA-REC
           CLOSE SA.
END PROGRAM PB346RT4.
*>--- test
*> id: pb337-read-into-not-admissible
*> rules: [SR-14.9.30.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.30.3 syntax rule 1: "The INTO phrase may be specified in a READ statement:
*> a) If no record description entry or only one record description is subordinate to the file
*> description entry, or b) If the data item referenced by identifier-1 and all record-names
*> associated with file-name-1 describe an alphanumeric group item or an elementary item of category
*> alphanumeric or category national."
*> NEITHER arm holds here: the FD carries TWO record descriptions, and identifier-1 (WS-NUM) is an
*> elementary item of category NUMERIC.  The rule exists because the two record descriptions share
*> ONE record area (13.4.2) and the phrase moves that area (14.9.30.4 GR4 b), so which description
*> the area holds is a run-time fact -- the only way the move's category can be known at compile
*> time is for every description, and the receiver, to be a shape a group move copies without
*> conversion.  COBOL1994.
*> Before kb/Work PB337 this program compiled and printed GOT=0000: the INTO operand was resolved
*> and never inspected, by either READ binder or by RETURN's.
*> All four editions are listed: the admissibility rule is an all-editions rule (it is the 1985
*> standard's rule too, worded "a group item or an elementary alphanumeric item"), and the two
*> shapes that make the 2023 wording narrower -- an ALPHANUMERIC group item rather than any group,
*> and category national -- cannot be declared below 2002 anyway.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB337N1.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb337n1.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 REC-A.
   05 A-1 PIC X(4).
01 REC-B.
   05 B-1 PIC 9(4) COMP.
WORKING-STORAGE SECTION.
01 WS-NUM PIC 9(4) COMP.
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT SQF
    READ SQF INTO WS-NUM
        AT END CONTINUE
    END-READ
    CLOSE SQF
    STOP RUN.
*>--- test
*> id: pb5211-read-into-alphabetic-refmod
*> rules: [SR-14.9.30.3-1]
*> portable: unverified
*>---
*> kb/Work PB5615: at --std 2002 §2002:8.5.2.1 lets an alphabetic item stand wherever an elementary alphanumeric one is permitted as an operand, so this source is refused at 85, 2014 and 2023 only (the 2002 twins are the pb5615-* cases).
*> kb/Work PB5211. READ's INTO phrase with two record descriptions is admitted only when identifier-1 and
*> every record-name "describe an alphanumeric group item or an elementary item of category alphanumeric or
*> category national" (ISO 1989:2023 14.9.30.3 SR1 b; §1985:IX.4.5.4 GR7 b, "a group item or an elementary
*> alphanumeric item", the same words in §1985:VII.4.4.4 GR7 for a sequential file).
*> WS-ALPHA (1:5) is a reference-modified item, and the unique data item reference modification creates "has the
*> same class and category as that defined for the data item referenced by data-name-1" except that the
*> categories numeric, numeric edited and alphanumeric edited are considered alphanumeric (§1985:IV.4.3.8.4.4
*> GR5; ISO 1989:2023 8.4.3.3.4 GR6). WS-ALPHA is PIC A, category alphabetic, which is none of the exceptions, so
*> the slice is category alphabetic as the item is, arm b does not hold, and arm a does not either (the FD has two
*> record descriptions): refused, as READ ... INTO WS-ALPHA is (COBOL1994). A compiler that reads every
*> reference-modified receiver as alphanumeric accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5211N.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb5211n.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 REC-A.
   05 A-1 PIC X(4).
01 REC-B.
   05 B-1 PIC X(4).
WORKING-STORAGE SECTION.
01 WS-ALPHA PIC A(10).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT SQF
    READ SQF INTO WS-ALPHA (1:5)
        AT END CONTINUE
    END-READ
    CLOSE SQF
    STOP RUN.
*>--- test
*> id: pb850-read-into-alphanumeric-edited-record
*> rules: [SR-14.9.30.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.30.3 SR1 admits READ ... INTO when "a) ... only one record description is
*> subordinate to the file description entry" or "b) ... the data item referenced by identifier-1
*> and all record-names associated with file-name-1 describe an alphanumeric group item or an
*> elementary item of category alphanumeric or category national". This FD has TWO records and
*> R2 (PIC XX/XX) is category ALPHANUMERIC-EDITED (8.5.2.4), so neither ground holds. The screen
*> read the category alone and accepted the INTO phrase (kb/Work PB850).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB850RIAE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb850riae.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 R1 PIC X(5).
01 R2 PIC XX/XX.
WORKING-STORAGE SECTION.
01 W PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT SQF
    READ SQF INTO W AT END CONTINUE END-READ
    CLOSE SQF
    STOP RUN.
*>--- test
*> id: pb337_into_receiver_admissible_2002
*> rules: [SR-14.9.30.3-1, SR-14.9.30.3-2, SR-14.9.34.3-2, SR-14.9.34.3-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.30.3 syntax rule 1 (READ) and 14.9.34.3 syntax rule 2 (RETURN) admit the
      *> INTO phrase on two grounds: a) "If no record description entry or only one record
      *> description is subordinate to the file description entry" (RETURN: "If only one record
      *> description is subordinate to the sort-merge file description entry"), or b) "If the data
      *> item referenced by identifier-1 and all record-names associated with file-name-1 describe
      *> an alphanumeric group item or an elementary item of category alphanumeric or category
      *> national."  14.9.30.3 SR2 and 14.9.34.3 SR3 add the strongly-typed-receiver rule.
      *> THIS PROGRAM IS THE OVER-REJECT GUARD for kb/Work PB337, which gave those four rules their
      *> first implementation: every case below is source the rules ADMIT, and each is written so a
      *> screen that read only one arm would reject it.
      *> DERIVATION -- every expected line follows from the rules named, nothing from the compiler.
      *>  . A: ONE record description, so arm a) admits the phrase OUTRIGHT and the receiver's
      *>    category is never consulted.  WS-NUM is category numeric, which arm b) does NOT admit --
      *>    a screen that tested only arm b) would reject this legal program.  14.9.30.4 GR4 b)
      *>    moves the record area to WS-NUM "according to the rules for the MOVE statement", and
      *>    Table 16 admits an alphanumeric sender into an integer numeric receiver, so the four
      *>    characters "0042" written into the record arrive as the value 42: A=0042.
      *>  . B: TWO record descriptions, so arm a) FAILS and arm b) carries it -- both record-names
      *>    and identifier-1 are alphanumeric group items (13.18.29.4 GR3: no GROUP-USAGE clause,
      *>    not strongly typed, not a variable-length group).  The move is a group move, 14.9.25.4
      *>    GR4, "the receiving area is filled without consideration for the individual elementary
      *>    or group items", so the record's four characters arrive unchanged: B=[WXYZ].
      *>  . R: the RETURN twin of B -- an SD with TWO record descriptions, both alphanumeric groups,
      *>    into an alphanumeric group.  14.9.34.3 SR2 arm b), and 14.9.34.4 GR5 b) for the move.
      *>    One record is released, so it is the one returned: R=[WXYZ].
      *>  . C: arm b)'s CATEGORY NATIONAL arm on identifier-1, over an FD with two alphanumeric-group
      *>    record descriptions.  It is asserted by COMPILING, not by a displayed value: the claim
      *>    is that a category-national identifier-1 is ADMITTED by arm b), and the corpus runner
      *>    compiles every enabled program -- a COBOL1994 here would fail this case.  The moved
      *>    value is deliberately not pinned, because a group-to-national move's result is
      *>    13.18.60.4 GR14's implementor-defined representation territory and not this rule's.
      *>  . D: 14.9.30.3 SR2 satisfied rather than broken -- identifier-1 is a strongly-typed group
      *>    item and there is EXACTLY ONE record area, itself a strongly-typed group of the same
      *>    type.  Both of the rule's obligations hold, so the phrase is admitted and the move is
      *>    the same-type move 14.9.25.3 SR2 requires: D=[ABCDEFGH].
      *> The whole receiving area is displayed inside [ ] so a trailing-blank difference cannot be
      *> trimmed away by the corpus runner's per-line trailing-space normalisation.
      *> The 2002 leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB337P2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb337p2f1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb337p2f2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF ASSIGN TO "pb337p2s.tmp".
           SELECT F3 ASSIGN TO "pb337p2f3.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       FD F2.
       01 REC-A.
          05 A-1 PIC X(4).
       01 REC-B.
          05 B-1 PIC X(4).
       SD SF.
       01 S-REC-A.
          05 SA-1 PIC X(4).
       01 S-REC-B.
          05 SB-1 PIC X(4).
       FD F3.
       01 F3-REC TYPE T1.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4).
       01 WS-SEND PIC X(4) VALUE "WXYZ".
       01 WS-GRP.
          05 WS-A PIC X(4).
       01 WS-NAT PIC N(4).
       01 T1 TYPEDEF STRONG.
          05 T1-A PIC X(8).
       01 WS-STRONG TYPE T1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "0042" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1 INTO WS-NUM AT END CONTINUE END-READ
           DISPLAY "A=" WS-NUM
           CLOSE F1
           OPEN OUTPUT F2
           MOVE WS-SEND TO A-1
           WRITE REC-A
           CLOSE F2
           OPEN INPUT F2
           READ F2 INTO WS-GRP AT END CONTINUE END-READ
           DISPLAY "B=[" WS-A "]"
           READ F2 INTO WS-NAT AT END CONTINUE END-READ
           CLOSE F2
           SORT SF ASCENDING SA-1
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           OPEN OUTPUT F3
           MOVE "ABCDEFGH" TO T1-A OF F3-REC
           WRITE F3-REC
           CLOSE F3
           OPEN INPUT F3
           READ F3 INTO WS-STRONG AT END CONTINUE END-READ
           DISPLAY "D=[" T1-A OF WS-STRONG "]"
           CLOSE F3
           DISPLAY "DONE"
           GOBACK.
       FEED.
           MOVE WS-SEND TO SA-1
           RELEASE S-REC-A.
       DRAIN.
           RETURN SF INTO WS-GRP AT END CONTINUE END-RETURN
           DISPLAY "R=[" WS-A "]".
END PROGRAM PB337P2.
*>--- test
*> id: pb337_into_receiver_admissible_2014
*> rules: [SR-14.9.30.3-1, SR-14.9.30.3-2, SR-14.9.34.3-2, SR-14.9.34.3-3]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.30.3 syntax rule 1 (READ) and 14.9.34.3 syntax rule 2 (RETURN) admit the
      *> INTO phrase on two grounds: a) "If no record description entry or only one record
      *> description is subordinate to the file description entry" (RETURN: "If only one record
      *> description is subordinate to the sort-merge file description entry"), or b) "If the data
      *> item referenced by identifier-1 and all record-names associated with file-name-1 describe
      *> an alphanumeric group item or an elementary item of category alphanumeric or category
      *> national."  14.9.30.3 SR2 and 14.9.34.3 SR3 add the strongly-typed-receiver rule.
      *> THIS PROGRAM IS THE OVER-REJECT GUARD for kb/Work PB337, which gave those four rules their
      *> first implementation: every case below is source the rules ADMIT, and each is written so a
      *> screen that read only one arm would reject it.
      *> DERIVATION -- every expected line follows from the rules named, nothing from the compiler.
      *>  . A: ONE record description, so arm a) admits the phrase OUTRIGHT and the receiver's
      *>    category is never consulted.  WS-NUM is category numeric, which arm b) does NOT admit --
      *>    a screen that tested only arm b) would reject this legal program.  14.9.30.4 GR4 b)
      *>    moves the record area to WS-NUM "according to the rules for the MOVE statement", and
      *>    Table 16 admits an alphanumeric sender into an integer numeric receiver, so the four
      *>    characters "0042" written into the record arrive as the value 42: A=0042.
      *>  . B: TWO record descriptions, so arm a) FAILS and arm b) carries it -- both record-names
      *>    and identifier-1 are alphanumeric group items (13.18.29.4 GR3: no GROUP-USAGE clause,
      *>    not strongly typed, not a variable-length group).  The move is a group move, 14.9.25.4
      *>    GR4, "the receiving area is filled without consideration for the individual elementary
      *>    or group items", so the record's four characters arrive unchanged: B=[WXYZ].
      *>  . R: the RETURN twin of B -- an SD with TWO record descriptions, both alphanumeric groups,
      *>    into an alphanumeric group.  14.9.34.3 SR2 arm b), and 14.9.34.4 GR5 b) for the move.
      *>    One record is released, so it is the one returned: R=[WXYZ].
      *>  . C: arm b)'s CATEGORY NATIONAL arm on identifier-1, over an FD with two alphanumeric-group
      *>    record descriptions.  It is asserted by COMPILING, not by a displayed value: the claim
      *>    is that a category-national identifier-1 is ADMITTED by arm b), and the corpus runner
      *>    compiles every enabled program -- a COBOL1994 here would fail this case.  The moved
      *>    value is deliberately not pinned, because a group-to-national move's result is
      *>    13.18.60.4 GR14's implementor-defined representation territory and not this rule's.
      *>  . D: 14.9.30.3 SR2 satisfied rather than broken -- identifier-1 is a strongly-typed group
      *>    item and there is EXACTLY ONE record area, itself a strongly-typed group of the same
      *>    type.  Both of the rule's obligations hold, so the phrase is admitted and the move is
      *>    the same-type move 14.9.25.3 SR2 requires: D=[ABCDEFGH].
      *> The whole receiving area is displayed inside [ ] so a trailing-blank difference cannot be
      *> trimmed away by the corpus runner's per-line trailing-space normalisation.
      *> The 2014 leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB337P3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb337p3f1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb337p3f2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF ASSIGN TO "pb337p3s.tmp".
           SELECT F3 ASSIGN TO "pb337p3f3.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       FD F2.
       01 REC-A.
          05 A-1 PIC X(4).
       01 REC-B.
          05 B-1 PIC X(4).
       SD SF.
       01 S-REC-A.
          05 SA-1 PIC X(4).
       01 S-REC-B.
          05 SB-1 PIC X(4).
       FD F3.
       01 F3-REC TYPE T1.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4).
       01 WS-SEND PIC X(4) VALUE "WXYZ".
       01 WS-GRP.
          05 WS-A PIC X(4).
       01 WS-NAT PIC N(4).
       01 T1 TYPEDEF STRONG.
          05 T1-A PIC X(8).
       01 WS-STRONG TYPE T1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "0042" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1 INTO WS-NUM AT END CONTINUE END-READ
           DISPLAY "A=" WS-NUM
           CLOSE F1
           OPEN OUTPUT F2
           MOVE WS-SEND TO A-1
           WRITE REC-A
           CLOSE F2
           OPEN INPUT F2
           READ F2 INTO WS-GRP AT END CONTINUE END-READ
           DISPLAY "B=[" WS-A "]"
           READ F2 INTO WS-NAT AT END CONTINUE END-READ
           CLOSE F2
           SORT SF ASCENDING SA-1
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           OPEN OUTPUT F3
           MOVE "ABCDEFGH" TO T1-A OF F3-REC
           WRITE F3-REC
           CLOSE F3
           OPEN INPUT F3
           READ F3 INTO WS-STRONG AT END CONTINUE END-READ
           DISPLAY "D=[" T1-A OF WS-STRONG "]"
           CLOSE F3
           DISPLAY "DONE"
           GOBACK.
       FEED.
           MOVE WS-SEND TO SA-1
           RELEASE S-REC-A.
       DRAIN.
           RETURN SF INTO WS-GRP AT END CONTINUE END-RETURN
           DISPLAY "R=[" WS-A "]".
END PROGRAM PB337P3.
*>--- test
*> id: pb337_into_receiver_admissible_2023
*> rules: [SR-14.9.30.3-1, SR-14.9.30.3-2, SR-14.9.34.3-2, SR-14.9.34.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.30.3 syntax rule 1 (READ) and 14.9.34.3 syntax rule 2 (RETURN) admit the
      *> INTO phrase on two grounds: a) "If no record description entry or only one record
      *> description is subordinate to the file description entry" (RETURN: "If only one record
      *> description is subordinate to the sort-merge file description entry"), or b) "If the data
      *> item referenced by identifier-1 and all record-names associated with file-name-1 describe
      *> an alphanumeric group item or an elementary item of category alphanumeric or category
      *> national."  14.9.30.3 SR2 and 14.9.34.3 SR3 add the strongly-typed-receiver rule.
      *> THIS PROGRAM IS THE OVER-REJECT GUARD for kb/Work PB337, which gave those four rules their
      *> first implementation: every case below is source the rules ADMIT, and each is written so a
      *> screen that read only one arm would reject it.
      *> DERIVATION -- every expected line follows from the rules named, nothing from the compiler.
      *>  . A: ONE record description, so arm a) admits the phrase OUTRIGHT and the receiver's
      *>    category is never consulted.  WS-NUM is category numeric, which arm b) does NOT admit --
      *>    a screen that tested only arm b) would reject this legal program.  14.9.30.4 GR4 b)
      *>    moves the record area to WS-NUM "according to the rules for the MOVE statement", and
      *>    Table 16 admits an alphanumeric sender into an integer numeric receiver, so the four
      *>    characters "0042" written into the record arrive as the value 42: A=0042.
      *>  . B: TWO record descriptions, so arm a) FAILS and arm b) carries it -- both record-names
      *>    and identifier-1 are alphanumeric group items (13.18.29.4 GR3: no GROUP-USAGE clause,
      *>    not strongly typed, not a variable-length group).  The move is a group move, 14.9.25.4
      *>    GR4, "the receiving area is filled without consideration for the individual elementary
      *>    or group items", so the record's four characters arrive unchanged: B=[WXYZ].
      *>  . R: the RETURN twin of B -- an SD with TWO record descriptions, both alphanumeric groups,
      *>    into an alphanumeric group.  14.9.34.3 SR2 arm b), and 14.9.34.4 GR5 b) for the move.
      *>    One record is released, so it is the one returned: R=[WXYZ].
      *>  . C: arm b)'s CATEGORY NATIONAL arm on identifier-1, over an FD with two alphanumeric-group
      *>    record descriptions.  It is asserted by COMPILING, not by a displayed value: the claim
      *>    is that a category-national identifier-1 is ADMITTED by arm b), and the corpus runner
      *>    compiles every enabled program -- a COBOL1994 here would fail this case.  The moved
      *>    value is deliberately not pinned, because a group-to-national move's result is
      *>    13.18.60.4 GR14's implementor-defined representation territory and not this rule's.
      *>  . D: 14.9.30.3 SR2 satisfied rather than broken -- identifier-1 is a strongly-typed group
      *>    item and there is EXACTLY ONE record area, itself a strongly-typed group of the same
      *>    type.  Both of the rule's obligations hold, so the phrase is admitted and the move is
      *>    the same-type move 14.9.25.3 SR2 requires: D=[ABCDEFGH].
      *> The whole receiving area is displayed inside [ ] so a trailing-blank difference cannot be
      *> trimmed away by the corpus runner's per-line trailing-space normalisation.
      *> The 2023 leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB337P4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb337p4f1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb337p4f2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF ASSIGN TO "pb337p4s.tmp".
           SELECT F3 ASSIGN TO "pb337p4f3.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       FD F2.
       01 REC-A.
          05 A-1 PIC X(4).
       01 REC-B.
          05 B-1 PIC X(4).
       SD SF.
       01 S-REC-A.
          05 SA-1 PIC X(4).
       01 S-REC-B.
          05 SB-1 PIC X(4).
       FD F3.
       01 F3-REC TYPE T1.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4).
       01 WS-SEND PIC X(4) VALUE "WXYZ".
       01 WS-GRP.
          05 WS-A PIC X(4).
       01 WS-NAT PIC N(4).
       01 T1 TYPEDEF STRONG.
          05 T1-A PIC X(8).
       01 WS-STRONG TYPE T1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "0042" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1 INTO WS-NUM AT END CONTINUE END-READ
           DISPLAY "A=" WS-NUM
           CLOSE F1
           OPEN OUTPUT F2
           MOVE WS-SEND TO A-1
           WRITE REC-A
           CLOSE F2
           OPEN INPUT F2
           READ F2 INTO WS-GRP AT END CONTINUE END-READ
           DISPLAY "B=[" WS-A "]"
           READ F2 INTO WS-NAT AT END CONTINUE END-READ
           CLOSE F2
           SORT SF ASCENDING SA-1
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           OPEN OUTPUT F3
           MOVE "ABCDEFGH" TO T1-A OF F3-REC
           WRITE F3-REC
           CLOSE F3
           OPEN INPUT F3
           READ F3 INTO WS-STRONG AT END CONTINUE END-READ
           DISPLAY "D=[" T1-A OF WS-STRONG "]"
           CLOSE F3
           DISPLAY "DONE"
           GOBACK.
       FEED.
           MOVE WS-SEND TO SA-1
           RELEASE S-REC-A.
       DRAIN.
           RETURN SF INTO WS-GRP AT END CONTINUE END-RETURN
           DISPLAY "R=[" WS-A "]".
END PROGRAM PB337P4.
*>--- test
*> id: pb334-read-key-sequential-org
*> rules: [SR-14.9.30.3-10]
*> portable: unverified
*>---
      *> kb/Work PB334 — ISO 14.9.30.3 SR10: "The KEY phrase may be specified only if ORGANIZATION IS
      *> INDEXED is specified in the file control entry for file-name-1." The rule was enforced on the
      *> KEYED binder arm only, which reaches RELATIVE files, so the diagnostic LOOKED present; the
      *> arm every SEQUENTIAL and LINE SEQUENTIAL file takes never called readKey() at all and the
      *> phrase was parsed and dropped in silence. Edition-invariant: 14.9.30.3 carries no edition
      *> marker on this clause and Annex E lists no change to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB334NKY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb334nky.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC.
           05 SQ-K       PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-ST         PIC XX.
       01  WS-K          PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT SQF
           MOVE "AAA" TO WS-K
           READ SQF KEY IS WS-K
           END-READ
           CLOSE SQF
           STOP RUN.
