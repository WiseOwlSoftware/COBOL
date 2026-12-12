      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb344_use_mode_invalid_key_85
      *> rules: [GR-14.9.30.4-28, 1985-GR-VIII.4.5.4-9, 1985-GR-IX.4.5.4-9]
      *> accept: [85]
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
       PROGRAM-ID. PB344K85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb344k85f.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "pb344k85g.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS G-K
               FILE STATUS IS G-ST.
           SELECT OPTIONAL OPTI ASSIGN TO "pb344k85i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS OI-K
               FILE STATUS IS OI-ST.
           SELECT OPTIONAL OPTR ASSIGN TO "pb344k85r.dat"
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
       END PROGRAM PB344K85.
      *>--- test
      *> id: pb370_read_relative_invalid_key
      *> rules: [GR-14.9.30.4-29]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.30.4 GR29: "For a relative file, execution of a READ
      *> statement sets the file position indicator to the value
      *> contained in the data item referenced by the RELATIVE KEY
      *> clause for the file, and the record whose relative record
      *> number equals the file position indicator is made available in
      *> the record area associated with file-name-1. If the physical
      *> file does not contain such a record, the invalid key condition
      *> exists and execution of the READ statement is unsuccessful.
      *> (See 9.1.14, Invalid key condition.)"
      *> §2023:9.1.14 2): with INVALID KEY written, control goes to its
      *> imperative statement and no exception procedure runs; 3): with
      *> no INVALID KEY phrase, "any applicable exception processing
      *> statements are executed" - here the file's USE procedure.
      *> '23' is the §2023:9.1.13.5 GR3a value: "an attempt is made to
      *> randomly access a record that does not exist in the physical
      *> file". FR holds relative record numbers 2, 4 and 5.
      *>   R4   random READ of RRN 4: found, NOT INVALID KEY, REC-4.
      *>   N4   READ NEXT: the indicator was SET FROM RK (4), so the
      *>        next record is 5.
      *>   R2   random READ of RRN 2, then N2 READ NEXT -> 4. N4 had
      *>        left the file at its last record, so only an indicator
      *>        re-set from RK (2) by the random READ can deliver 4
      *>        here.
      *>   R3   RRN 3 was never written: INVALID KEY, '23'.
      *>   R9   RRN 9 is past the last record: INVALID KEY, '23'.
      *>   R0   RRN 0 numbers no record (relative records number from
      *>        1): INVALID KEY, '23'.
      *>   R7   RRN 7, no INVALID KEY phrase: 9.1.14 3) runs the USE
      *>        procedure for FR (USE-FR 23), then the next statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370RI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "pb370ri.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD FR.
       01 R-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 ST PIC XX.
       01  RK-E PIC ZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FR.
       D-FR-P.
           DISPLAY "USE-FR " ST.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT FR
           MOVE 2 TO RK MOVE "REC-2" TO R-REC WRITE R-REC
           MOVE 4 TO RK MOVE "REC-4" TO R-REC WRITE R-REC
           MOVE 5 TO RK MOVE "REC-5" TO R-REC WRITE R-REC
           CLOSE FR
           OPEN INPUT FR
           MOVE 4 TO RK
           READ FR
               INVALID KEY DISPLAY "R4 INVALID"
               NOT INVALID KEY DISPLAY "R4 FOUND"
           END-READ
           DISPLAY "R4 " ST " " R-REC
           READ FR NEXT AT END DISPLAY "N4 AT END" END-READ
           MOVE RK TO RK-E
           DISPLAY "N4 " ST " " RK-E " " R-REC
           MOVE 2 TO RK
           READ FR
               INVALID KEY DISPLAY "R2 INVALID"
           END-READ
           DISPLAY "R2 " ST " " R-REC
           READ FR NEXT AT END DISPLAY "N2 AT END" END-READ
           MOVE RK TO RK-E
           DISPLAY "N2 " ST " " RK-E " " R-REC
           MOVE 3 TO RK
           READ FR
               INVALID KEY DISPLAY "R3 INVALID"
               NOT INVALID KEY DISPLAY "R3 FOUND"
           END-READ
           DISPLAY "R3 " ST
           MOVE 9 TO RK
           READ FR
               INVALID KEY DISPLAY "R9 INVALID"
               NOT INVALID KEY DISPLAY "R9 FOUND"
           END-READ
           DISPLAY "R9 " ST
           MOVE 0 TO RK
           READ FR
               INVALID KEY DISPLAY "R0 INVALID"
               NOT INVALID KEY DISPLAY "R0 FOUND"
           END-READ
           DISPLAY "R0 " ST
           MOVE 7 TO RK
           READ FR
           DISPLAY "R7 " ST
           CLOSE FR
           EXIT PROGRAM.
       END PROGRAM PB370RI.
      *>--- test
      *> id: pb5077-read-into-own-record-area
      *> rules: [GR-14.9.30.4-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5077 - 1985:VII.4.4.3 SR1: "The storage area associated with identifier-1 and the record area associated with file-name-1
      *>   must not be the same storage area." (cite.py: OK); 2002:14.8.29.2 SR2 says the same with "shall". SREC is the only record of SF, so
      *>   it IS the record area. COBOL-2014 drops the rule (2014:E.3 item 21) for the overlapping-operand rules (kb/Work PB5270).
      *>   conformance:pb5077_from_into_outside_the_record_area is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5077N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5077N1.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT SF.
           READ SF INTO SREC AT END DISPLAY "E".
           CLOSE SF.
           STOP RUN.
      *>--- test
      *> id: pb5386_read_into_subscript_after_read
      *> rules: [GR-14.9.30.4-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5386. READ ... INTO identifier-1 identifies
      *> identifier-1 after the record is read: "Item identification
      *> of the data item referenced by identifier-1 is done after the
      *> record has been read and immediately before it is moved to
      *> the data item" (ISO 14.9.30.4 GR4 b); in 1985 "Any
      *> subscripting associated with identifier-1 is evaluated after
      *> the record has been read" (VII.4.4.4 GR8b). The subscript SEQ
      *> is in the record read, so A3 goes to WE (3), B1 to WE (1) and
      *> C2 to WE (2). The FD's two record descriptions make SEQ a
      *> window of the shared record area, the subscript form that was
      *> evaluated before the READ. The fourth READ is at end: the
      *> implied MOVE does not occur and WN keeps its value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5386RD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5386rd.dat"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05 K1 PIC X.
           05 SEQ PIC 9.
       01  FR-ALT PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  WT.
           05 WE PIC X(2) OCCURS 3 VALUE "..".
       01  WN PIC X(2) VALUE "IN".
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F.
           MOVE "A3" TO FR. WRITE FR.
           MOVE "B1" TO FR. WRITE FR.
           MOVE "C2" TO FR-ALT. WRITE FR-ALT.
           CLOSE F.
           OPEN INPUT F.
           MOVE 1 TO SEQ.
           PERFORM 3 TIMES
             READ F INTO WE (SEQ) AT END DISPLAY "EARLY END"
             END-READ
           END-PERFORM.
           READ F INTO WN AT END DISPLAY "AT END " FS
           END-READ.
           CLOSE F.
           DISPLAY "WT[" WT "] WN[" WN "]".
           EXIT PROGRAM.
       END PROGRAM PB5386RD.
      *>--- test
      *> id: pb5412-read-into-open-refmod-of-varying-record
      *> rules: [GR-14.9.30.4-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5412 - 1985:VII.4.4.3 SR1: "The storage area associated
      *>   with identifier-1 and the record area associated with file-name-1
      *>   must not be the same storage area." RR (1:) is RR whatever
      *>   length its OCCURS DEPENDING ON table gives it (2023:8.4.3.3.4
      *>   GR5c); refused COBOL6827 at 85 and 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5412N6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5412N6.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  RR.
           05 RN PIC 99.
           05 RDAT PIC X OCCURS 1 TO 8 TIMES DEPENDING ON RN.
       PROCEDURE DIVISION.
       P1.
           OPEN INPUT F1.
           READ F1 INTO RR (1:) AT END CONTINUE END-READ.
           CLOSE F1.
           STOP RUN.
      *>--- test
      *> id: l1_read_into_unsuccessful
      *> rules: [GR-14.9.30.4-4, GR-14.9.30.4-5]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.30.4 GR5 — "If the execution of a READ statement with
      *> the INTO phrase is unsuccessful, the content of the data item
      *> referenced by identifier-1 is unchanged and item identification
      *> of the data item referenced by identifier-1 is not done."
      *> Two obligations, one per leg.
      *>
      *> LEG B - CONTENT UNCHANGED.  identifier-1 is loaded with "KEEP"
      *> immediately before an at end READ INTO.  GR5 requires "KEEP"
      *> back; an implementation that ran the GR4b move anyway would
      *> hand back the record area, which still holds the "AAAA" of the
      *> successful LEG A read (GR18 leaves it undefined after an
      *> unsuccessful read, so ANY value other than "KEEP" fails GR5).
      *>
      *> LEG C - ITEM IDENTIFICATION NOT DONE.  identifier-1 is TE(IDX)
      *> with IDX = 5 over a 3-occurrence table, so identifying the item
      *> sets EC-BOUND-SUBSCRIPT (§2023:8.4.2.3.4 GR2, Table 13 fatal).
      *> C1 is the SUCCESSFUL read: GR4b says "Item identification of
      *> the data item referenced by identifier-1 is done after the
      *> record has been read and immediately before it is moved", so
      *> the condition MUST be raised there — that is the positive
      *> control proving the declarative is live and the subscript
      *> really is out of range.  C2 is the at end read: GR5 forbids the
      *> identification, so NO "IDENT=" line may stand between "C1=00"
      *> and "C2-ATEND=10".  The trailing MOVE re-fires the declarative
      *> to show it is still armed after the READs.
      *> The I-O status is stored before the implicit move, so C1 prints
      *> '00' even though the fatal condition was raised inside it.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RD05A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1rd05a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       01 WS-T PIC X(4).
       01 TBL.
          05 TE PIC X(4) OCCURS 3 TIMES.
       01 IDX PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "IDENT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "AAAA" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT F.
      *> LEG A - the successful READ INTO (GR4b) loads the record.
           MOVE "ZZZZ" TO WS-T.
           READ F INTO WS-T AT END DISPLAY "A-ATEND" END-READ.
           DISPLAY "A=" F-ST " " WS-T.
      *> LEG B - the at end READ INTO leaves identifier-1 unchanged.
           MOVE "KEEP" TO WS-T.
           READ F INTO WS-T AT END DISPLAY "B-ATEND=" F-ST END-READ.
           DISPLAY "B=" F-ST " " WS-T.
           CLOSE F.
      *> LEG C - item identification of identifier-1.
           OPEN INPUT F.
           READ F INTO TE (IDX) AT END DISPLAY "C1-ATEND" END-READ.
           DISPLAY "C1=" F-ST.
           READ F INTO TE (IDX)
               AT END DISPLAY "C2-ATEND=" F-ST
           END-READ.
           DISPLAY "C2=" F-ST.
           CLOSE F.
      *> The declarative is still armed - a direct reference fires it.
           MOVE TE (IDX) TO WS-T.
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM L1RD05A.
      *>--- test
      *> id: pb5077_from_into_outside_the_record_area
      *> rules: [GR-14.9.30.4-4, GR-14.9.51.4-5, GR-14.9.35.4-7, GR-14.9.32.4-4, GR-14.9.34.4-5]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5077 - the LEGAL side of the record-area operand rule (1985:VII.4.4.3 SR1, VII.4.7.3 SR1, VII.4.5.3 SR1, XI.4.2.3 SR3,
      *>   XI.4.3.3 SR1; 2002:14.8.29.2 SR2 and four siblings; cite.py: OK): every FROM and INTO operand is a Working-Storage item, never the
      *>   file's record area. conformance:negative/pb5077-read-into-own-record-area and its four siblings are the refused side.
      *> DERIVATION. WRITE FROM stores ABCDEFGH. READ INTO moves the record to WS-IN: IN=ABCDEFGH. REWRITE FROM stores 12345678 over it
      *>   (2023:14.9.35.4 GR7 b), and the record read back is NOW=12345678. RELEASE FROM sends BBBB then AAAA; the SORT orders them by SK
      *>   and RETURN INTO delivers AAAA, then BBBB.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5077P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5077P1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SRT ASSIGN TO "PB5077P1.SRT".
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC PIC X(8).
       SD  SRT.
       01  SR.
           05  SK PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-OUT PIC X(8).
       01  WS-IN  PIC X(8).
       01  WS-NEW PIC X(8).
       01  WS-A   PIC X(4).
       01  WS-B   PIC X(4).
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "ABCDEFGH" TO WS-OUT.
           WRITE SREC FROM WS-OUT.
           CLOSE SF.
           OPEN I-O SF.
           READ SF INTO WS-IN AT END DISPLAY "EOF".
           DISPLAY "IN=" WS-IN.
           MOVE "12345678" TO WS-NEW.
           REWRITE SREC FROM WS-NEW.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "EOF".
           DISPLAY "NOW=" SREC.
           CLOSE SF.
           SORT SRT ASCENDING KEY SK
               INPUT PROCEDURE IS IN-SECT
               OUTPUT PROCEDURE IS OUT-SECT.
           EXIT PROGRAM.
       IN-SECT SECTION.
       IN-PARA.
           MOVE "BBBB" TO WS-A.
           RELEASE SR FROM WS-A.
           MOVE "AAAA" TO WS-A.
           RELEASE SR FROM WS-A.
       OUT-SECT SECTION.
       OUT-PARA.
           RETURN SRT INTO WS-B AT END GO TO OUT-EXIT.
           DISPLAY "S=" WS-B.
           GO TO OUT-PARA.
       OUT-EXIT.
           EXIT.
       END PROGRAM PB5077P1.
      *>--- test
      *> id: l1_read_self_lock_ignored
      *> rules: [GR-14.9.30.4-8]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.30.4 GR8 — "If record locking is enabled for the file
      *> connector referenced by file-name-1 and the record identified
      *> for access by the general rules for the READ statement is
      *> locked by THAT file connector, the record lock is ignored and
      *> the READ operation proceeds as if the record were not locked."
      *> §2023:9.1.16 says the same from the other side: "A locked record may
      *> be re-accessed by the same file connector that holds the lock."
      *>
      *> WHY MULTIPLE RECORD LOCKING IS LOAD-BEARING HERE.  Under SINGLE
      *> record locking 12.4.5.9.4 GR6 makes "execution of any I-O
      *> statement except START release any previously locked record in
      *> that file for that file connector", so a re-read of a record
      *> this connector locked cannot be told apart from a re-read of a
      *> record whose lock had already been dropped — "ignored" and
      *> "released first" are the same observation.  The LOCK ON
      *> MULTIPLE RECORDS phrase (12.4.5.9.4 GR7) suppresses that release,
      *> so the lock demonstrably still stands across R3.  MULTIPLE
      *> requires a non-sequential organization and access mode
      *> (12.4.5.9.3 SR2), hence relative + ACCESS RANDOM.
      *>
      *> R1  F1's read of record 1 locks it (12.4.5.9.4 GR4, automatic).
      *> R2  F2's read of record 1 is refused '51' — the lock is REAL.
      *> R3  F1 reads record 2, which under MULTIPLE locking is added to
      *>     F1's held locks; record 1's lock is NOT released.
      *> R4  F1 reads record 1 again.  GR8: the lock is ignored, the
      *>     read succeeds and R001 is made available.  A '51' here
      *>     would mean the self-held lock was treated as foreign.
      *> R5  F2 is STILL refused '51' — proof that R4 ignored the lock
      *>     rather than releasing it, which is the GR6 confound.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RD08A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "l1rd08a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT F1 ASSIGN TO "l1rd08a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               FILE STATUS IS ST1
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS.
           SELECT F2 ASSIGN TO "l1rd08a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2
               FILE STATUS IS ST2
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 S-REC PIC X(4).
       FD F1.
       01 R1-REC PIC X(4).
       FD F2.
       01 R2-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST0 PIC XX.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       01 K1  PIC 9(4).
       01 K2  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FS.
           MOVE "R001" TO S-REC.
           WRITE S-REC.
           MOVE "R002" TO S-REC.
           WRITE S-REC.
           CLOSE FS.
           OPEN INPUT F1.
           OPEN INPUT F2.
      *> R1 - automatic locking takes record 1 for F1.
           MOVE 1 TO K1.
           READ F1.
           DISPLAY "R1=" ST1 " " R1-REC.
      *> R2 - the lock is real: another connector is refused.
           MOVE 1 TO K2.
           READ F2.
           DISPLAY "R2=" ST2.
      *> R3 - multiple locking: record 2 is added, record 1 is kept.
           MOVE 2 TO K1.
           READ F1.
           DISPLAY "R3=" ST1 " " R1-REC.
      *> R4 - GR8: F1's own lock on record 1 is ignored.
           MOVE 1 TO K1.
           READ F1.
           DISPLAY "R4=" ST1 " " R1-REC.
      *> R5 - the lock was ignored, not released.
           MOVE 1 TO K2.
           READ F2.
           DISPLAY "R5=" ST2.
           CLOSE F1.
           CLOSE F2.
           GOBACK.
       END PROGRAM L1RD08A.
      *>--- test
      *> id: pb5211-read-into-edited-refmod
      *> rules: [SR-14.9.30.3-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5211, the admitted twin of pb5211-read-into-alphabetic-refmod. The FD has two record
      *> descriptions, both alphanumeric groups, so READ ... INTO is admitted only when identifier-1 is a group item or
      *> an elementary item of category alphanumeric (§1985:IX.4.5.4 GR7 b; ISO 1989:2023 14.9.30.3 SR1 b).
      *> WS-EDIT is numeric edited, which no arm admits, but WS-EDIT (2:4) is a reference-modified item, and the
      *> categories numeric, numeric edited and alphanumeric edited become alphanumeric under reference modification
      *> (§1985:IV.4.3.8.4.4 GR5; ISO 1989:2023 8.4.3.3.4 GR6 c): the statement is legal. The record is moved to the slice
      *> as a group move, so the slice holds WXYZ: S=[WXYZ]. A compiler that reads the base item's category refuses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5211P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb5211p.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 REC-A.
          05 A-1 PIC X(4).
       01 REC-B.
          05 B-1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-EDIT PIC ZZZ9.99.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQF
           MOVE "WXYZ" TO A-1
           WRITE REC-A
           CLOSE SQF
           OPEN INPUT SQF
           READ SQF INTO WS-EDIT (2:4)
               AT END CONTINUE
           END-READ
           DISPLAY "S=[" WS-EDIT (2:4) "]"
           CLOSE SQF
           EXIT PROGRAM.
       END PROGRAM PB5211P.
      *>--- test
      *> id: pb337_into_receiver_admissible_85
      *> rules: [SR-14.9.30.3-1, SR-14.9.34.3-2]
      *> accept: [85]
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
      *>    characters "0042" written into the record arrive as the value 42: A=  42.
      *>  . B: TWO record descriptions, so arm a) FAILS and arm b) carries it -- both record-names
      *>    and identifier-1 are alphanumeric group items (13.18.29.4 GR3: no GROUP-USAGE clause,
      *>    not strongly typed, not a variable-length group).  The move is a group move, 14.9.25.4
      *>    GR4, "the receiving area is filled without consideration for the individual elementary
      *>    or group items", so the record's four characters arrive unchanged: B=[WXYZ].
      *>  . R: the RETURN twin of B -- an SD with TWO record descriptions, both alphanumeric groups,
      *>    into an alphanumeric group.  14.9.34.3 SR2 arm b), and 14.9.34.4 GR5 b) for the move.
      *>    One record is released, so it is the one returned: R=[WXYZ].
      *> The whole receiving area is displayed inside [ ] so a trailing-blank difference cannot be
      *> trimmed away by the corpus runner's per-line trailing-space normalisation.
      *> The 85 leg: TYPEDEF/TYPE and USAGE NATIONAL are COBOL-2002 introductions, so cases C and D
      *> are absent here -- 14.9.30.3 SR2 is unreachable at 1985 by construction.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB337P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb337p1f1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb337p1f2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF ASSIGN TO "pb337p1s.tmp".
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
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4).
       01 WS-SEND PIC X(4) VALUE "WXYZ".
       01 WS-GRP.
          05 WS-A PIC X(4).
       01  WS-NUM-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "0042" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1 INTO WS-NUM AT END CONTINUE END-READ
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY "A=" WS-NUM-E
           CLOSE F1
           OPEN OUTPUT F2
           MOVE WS-SEND TO A-1
           WRITE REC-A
           CLOSE F2
           OPEN INPUT F2
           READ F2 INTO WS-GRP AT END CONTINUE END-READ
           DISPLAY "B=[" WS-A "]"
           CLOSE F2
           SORT SF ASCENDING SA-1
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           DISPLAY "DONE"
           EXIT PROGRAM.
       FEED.
           MOVE WS-SEND TO SA-1
           RELEASE S-REC-A.
       DRAIN.
           RETURN SF INTO WS-GRP AT END CONTINUE END-RETURN
           DISPLAY "R=[" WS-A "]".
       END PROGRAM PB337P1.
      *>--- test
      *> id: pb5794-read-key-numeric-twin
      *> rules: [SR-14.9.30.3-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5794 - ISO 14.9.30.3 SR11 requires the KEY operand to be a record key of file-name-1; the operand here is not.
      *> IX-NUM (PIC 9(4), class numeric) is the same width as the record key IX-KEY (PIC X(4), class
      *> alphanumeric) and begins at its character position, in a second record description of the file. The
      *> implicit key of GR4 is an item of the key's own class, category and usage, so a numeric item is no key:
      *> the positional match once compared offset and width alone and accepted it. The leg fails if it compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5794R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb5794r.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(4).
          05 IX-DATA PIC X(5).
       01 IX-REC2.
          05 IX-NUM  PIC 9(4).
          05 FILLER  PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT IXF
           MOVE 2222 TO IX-NUM
           READ IXF KEY IS IX-NUM
               INVALID KEY DISPLAY "INVALID"
           END-READ
           CLOSE IXF
           STOP RUN.
      *>--- test
      *> id: pb5877-read-key-redefines-own-record
      *> rules: [SR-14.9.30.3-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5877 - ISO 14.9.30.3 SR11 requires the KEY operand to be specified as a record key of file-name-1.
      *> IX-KR REDEFINES the record key IX-KEY inside the key's OWN record description entry. The implicit keys of
      *> 12.4.5.12.4 GR4 reach all OTHER record description entries of the file, so IX-KR is no key. The leg fails
      *> if it compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5877R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb5877r.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(4).
          05 IX-KR REDEFINES IX-KEY PIC X(4).
          05 IX-DATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT IXF
           READ IXF KEY IS IX-KR
               INVALID KEY DISPLAY "INVALID"
           END-READ
           CLOSE IXF
           STOP RUN.
