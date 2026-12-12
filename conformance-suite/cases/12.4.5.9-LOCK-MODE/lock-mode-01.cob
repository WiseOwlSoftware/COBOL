      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: gn1_lock_mode_omitted_implementor_default
      *> rules: [GR-12.4.5.9.4-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.4.5.9.4 GR1b.2 — clause-less connector sets no lock
      *> RULE §2023:12.4.5.9.4 GR1 (cite.py --check 12.4.5.9.4 OK, 1) b) 2.):
      *>   "If the LOCK MODE clause is omitted from a file control
      *>   entry, ... b) If there is no SHARING clause in that file
      *>   control entry, ... 2. If an OPEN statement for the
      *>   associated file connector has no SHARING phrase, the type
      *>   of record locking for that opening of a shared file
      *>   associated with that file connector is defined by the
      *>   implementor. The implementor may ... specify that the
      *>   default is no record locking."
      *> The implementor's choice (docs/CONFORMANCE.md DOC-A.1-153) is
      *>   NO RECORD LOCKING: such a connector sets no record lock, and
      *>   an explicit WITH LOCK phrase obtains nothing. Branches a) and
      *>   b) 1. are 2002/l1_lock_mode_omitted_sets_no_lock; this
      *>   program is the discriminating pin of b) 2. that golden left
      *>   open (its blocker, kb/Work PB322, has landed).
      *> SHAPE. Two legs, each: connector X opens INPUT with NO SHARING
      *>   phrase, the OBSERVER FE opens INPUT, X reads record 1 WITH
      *>   LOCK, then FE reads record 1. The legs differ ONLY in X's
      *>   file control entry:
      *>   LEG X  FX: neither a SHARING nor a LOCK MODE clause: the
      *>          subject, GR1 b) 2.
      *>   LEG M  FM: FX plus LOCK MODE IS MANUAL, the CONTROL: it shows
      *>          FE really does see a lock its opener sets, so X2='00'
      *>          is the absence of a lock and not a blind observer.
      *> SHARING MODES. §2023:9.1.15: with no phrase and no SHARING clause
      *>   "the implementor defines the sharing mode"; the choice
      *>   (DOC-A.1-131, 2002/pb322_default_sharing_by_open_mode) is
      *>   SHARING WITH READ ONLY for OPEN INPUT, and a LOCK MODE clause
      *>   alone is not a sharing specification, so FX and FM both open
      *>   in the read only mode, where "Record locks are in effect"
      *>   (§2023:9.1.15 GR2); "The rules are the same for a given standard
      *>   sharing mode regardless of whether the sharing mode is ...
      *>   specified as the default by the implementor" (§2023:9.1.15).
      *> The OBSERVER FE: SHARING WITH READ ONLY + LOCK MODE IS MANUAL,
      *>   so §2023:14.9.30.4 GR9 applies to its READ: a record locked by
      *>   another file connector is a record operation conflict and,
      *>   with no RETRY phrase, I-O status 51 (§2023:9.1.13.8 GR1). Its plain
      *>   READ sets no lock of its own (§2023:14.9.30.4 GR11d).
      *> WITH LOCK is legal on FX and FM: neither specifies automatic
      *>   locking (§2023:14.9.30.3 SR4).
      *> DERIVATION of every output line (records R001, R002 seeded):
      *>   SEED=00     the seeding OPEN OUTPUT meets no other connector.
      *>   X-OPEN=00 00  FX: READ ONLY input, nothing else open; FE:
      *>               Table 19, a READ ONLY input request beside a READ
      *>               ONLY input connector is a normal open.
      *>   X1=00 R001  FX's READ finds record 1, which nobody locks.
      *>   X2=00 R001  GR1 b) 2. with the no-record-locking default: FX
      *>               set no lock, so FE's READ meets none - '00'.
      *>   M-OPEN=00 00  as X-OPEN (FM has the same sharing mode).
      *>   M1=00 R001  FM's READ WITH LOCK: manual mode, LOCK phrase
      *>               written, locks in effect (read only mode) - the
      *>               lock on record 1 IS set (§2023:12.4.5.9.4 GR5,
      *>               §2023:14.9.30.4 GR11d).
      *>   M2=51       FE's READ of record 1, locked by FM: GR9 conflict
      *>               no RETRY - '51'; the record area is not shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GN1LKD01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "gn1lkd01.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT FX ASSIGN TO "gn1lkd01.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KX
               FILE STATUS IS STX.
           SELECT FM ASSIGN TO "gn1lkd01.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KM
               FILE STATUS IS STM
               LOCK MODE IS MANUAL.
           SELECT FE ASSIGN TO "gn1lkd01.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KE
               FILE STATUS IS STE
               SHARING WITH READ ONLY
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 S-REC PIC X(4).
       FD FX.
       01 X-REC PIC X(4).
       FD FM.
       01 M-REC PIC X(4).
       FD FE.
       01 E-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST0 PIC XX.
       01 STX PIC XX.
       01 STM PIC XX.
       01 STE PIC XX.
       01 KX  PIC 9(4).
       01 KM  PIC 9(4).
       01 KE  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> Seed two records; no other connector is open.
           OPEN OUTPUT FS.
           MOVE "R001" TO S-REC.
           WRITE S-REC.
           MOVE "R002" TO S-REC.
           WRITE S-REC.
           CLOSE FS.
           DISPLAY "SEED=" ST0.
      *> LEG X - no SHARING clause, no LOCK MODE, no OPEN phrase:
      *> GR1 b) 2.
           OPEN INPUT FX.
           OPEN INPUT FE.
           DISPLAY "X-OPEN=" STX " " STE.
           MOVE 1 TO KX.
           READ FX WITH LOCK.
           DISPLAY "X1=" STX " " X-REC.
           MOVE 1 TO KE.
           READ FE.
           DISPLAY "X2=" STE " " E-REC.
           CLOSE FX.
           CLOSE FE.
      *> LEG M - CONTROL: LEG X plus LOCK MODE IS MANUAL.
           OPEN INPUT FM.
           OPEN INPUT FE.
           DISPLAY "M-OPEN=" STM " " STE.
           MOVE 1 TO KM.
           READ FM WITH LOCK.
           DISPLAY "M1=" STM " " M-REC.
           MOVE 1 TO KE.
           READ FE.
           DISPLAY "M2=" STE.
           CLOSE FM.
           CLOSE FE.
           GOBACK.
       END PROGRAM GN1LKD01.
      *>--- test
      *> id: l1_lock_mode_omitted_sets_no_lock
      *> rules: [GR-12.4.5.9.4-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.4.5.9.4 GR1 a) and b) 1. — LOCK MODE omitted: a
      *> SHARING clause, or an OPEN SHARING phrase, sets no record lock.
      *> RULE §2023:12.4.5.9.4 GR1 (cite.py --check 12.4.5.9.4 OK, 1) a) and
      *>   1) b) 1.): "If the LOCK MODE clause is omitted from a file
      *>   control entry, a) If there is a SHARING clause in that file
      *>   control entry, no record locks are set by the execution of
      *>   I-O statements through the associated file connector.
      *>   b) If there is no SHARING clause in that file control entry,
      *>   1. If an OPEN statement for the associated file connector has
      *>   a SHARING phrase, no record locks are set by the execution of
      *>   I-O statements for that opening of the associated file
      *>   connector."
      *> (GR1 b) 2. — no clause and no phrase — is the implementor's
      *>   choice and is NOT pinned here or by any plain-read test: a
      *>   MANUAL default also sets no lock on a plain READ (14.9.30.4
      *>   GR11 d)). The discriminating pin, READ ... WITH LOCK through
      *>   a clause-less connector observed by another connector, is
      *>   2002/gn1_lock_mode_omitted_implementor_default; this program
      *>   is the evidence for a) and b) 1., and the two close GR1.)
      *> SHAPE. Three legs, each: connector X opens INPUT with the READ
      *>   ONLY sharing mode, the OBSERVER FE opens INPUT, X reads
      *>   record 1 WITH LOCK, then FE reads record 1. The legs differ
      *>   ONLY in X's file control entry:
      *>   LEG A  FA: SHARING WITH READ ONLY clause, no LOCK MODE:
      *>          GR1 a).
      *>   LEG B  FB: no SHARING clause, no LOCK MODE; the READ ONLY
      *>          mode comes from the OPEN phrase: GR1 b) 1.
      *>   LEG C  FC: FB plus LOCK MODE IS MANUAL, the CONTROL: it shows
      *>          FE really does see a lock X sets, so A2/B2 = '00' is
      *>          the absence of a lock and not a blind observer.
      *> The OBSERVER FE: SHARING WITH READ ONLY + LOCK MODE IS MANUAL.
      *>   Record locking is enabled for it (§2023:9.1.15 GR2: of the read
      *>   only mode "Record locks are in effect"; it has a LOCK MODE),
      *>   so §2023:14.9.30.4 GR9 applies to its READ: a record "locked by
      *>   another file connector" is a record operation conflict, and
      *>   with no RETRY phrase the READ gets I-O status 51 (§2023:9.1.13.8
      *>   1): "an attempt to access a record that is currently locked
      *>   by another file connector"). A plain READ on FE sets no lock
      *>   of its own (§2023:14.9.30.4 GR11d: manual mode, no LOCK phrase).
      *> WHY THE READ ONLY MODE EVERYWHERE: §2023:14.9.27.3 SR8 requires a
      *>   LOCK MODE clause whenever the ALL phrase is in effect, so a
      *>   LOCK-MODE-less entry cannot use ALL OTHER. Table 19: an INPUT
      *>   open requesting READ ONLY against an existing read only /
      *>   input connector is a "Normal open", so every OPEN succeeds.
      *>   WITH LOCK is legal on FA/FB/FC: none specifies automatic
      *>   locking (§2023:14.9.30.3 SR4).
      *> DERIVATION of every output line (records R001, R002 seeded):
      *>   A1=00 R001  FA's READ finds record 1, which nobody locks.
      *>   A2=00 R001  GR1 a): FA set no lock, so FE's READ of record 1
      *>               meets no lock — no conflict, '00'.
      *>   B1=00 R001  as A1.
      *>   B2=00 R001  GR1 b) 1.: the OPEN had a SHARING phrase, so FB
      *>               set no lock — '00'.
      *>   C1=00 R001  FC's READ WITH LOCK: manual mode, LOCK phrase
      *>               written, locks in effect (read only mode) — the
      *>               lock on record 1 IS set (§2023:12.4.5.9.4 GR5,
      *>               §2023:14.9.30.4 GR11d).
      *>   C2=51       FE's READ of record 1, locked by FC: GR9 conflict
      *>               no RETRY — '51'; the record area is not shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1LKM01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "l1lkm01.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT FA ASSIGN TO "l1lkm01.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KA
               FILE STATUS IS STA
               SHARING WITH READ ONLY.
           SELECT FB ASSIGN TO "l1lkm01.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KB
               FILE STATUS IS STB.
           SELECT FC ASSIGN TO "l1lkm01.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KC
               FILE STATUS IS STC
               LOCK MODE IS MANUAL.
           SELECT FE ASSIGN TO "l1lkm01.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KE
               FILE STATUS IS STE
               SHARING WITH READ ONLY
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 S-REC PIC X(4).
       FD FA.
       01 A-REC PIC X(4).
       FD FB.
       01 B-REC PIC X(4).
       FD FC.
       01 C-REC PIC X(4).
       FD FE.
       01 E-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST0 PIC XX.
       01 STA PIC XX.
       01 STB PIC XX.
       01 STC PIC XX.
       01 STE PIC XX.
       01 KA  PIC 9(4).
       01 KB  PIC 9(4).
       01 KC  PIC 9(4).
       01 KE  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> Seed two records; no other connector is open.
           OPEN OUTPUT FS.
           MOVE "R001" TO S-REC.
           WRITE S-REC.
           MOVE "R002" TO S-REC.
           WRITE S-REC.
           CLOSE FS.
      *> LEG A - SHARING clause, no LOCK MODE: GR1 a).
           OPEN INPUT FA.
           OPEN INPUT FE.
           MOVE 1 TO KA.
           READ FA WITH LOCK.
           DISPLAY "A1=" STA " " A-REC.
           MOVE 1 TO KE.
           READ FE.
           DISPLAY "A2=" STE " " E-REC.
           CLOSE FA.
           CLOSE FE.
      *> LEG B - no SHARING clause, no LOCK MODE, OPEN SHARING phrase:
      *> GR1 b) 1.
           OPEN INPUT SHARING WITH READ ONLY FB.
           OPEN INPUT FE.
           MOVE 1 TO KB.
           READ FB WITH LOCK.
           DISPLAY "B1=" STB " " B-REC.
           MOVE 1 TO KE.
           READ FE.
           DISPLAY "B2=" STE " " E-REC.
           CLOSE FB.
           CLOSE FE.
      *> LEG C - CONTROL: LEG B plus LOCK MODE IS MANUAL.
           OPEN INPUT SHARING WITH READ ONLY FC.
           OPEN INPUT FE.
           MOVE 1 TO KC.
           READ FC WITH LOCK.
           DISPLAY "C1=" STC " " C-REC.
           MOVE 1 TO KE.
           READ FE.
           DISPLAY "C2=" STE.
           CLOSE FC.
           CLOSE FE.
           GOBACK.
       END PROGRAM L1LKM01.
      *>--- test
      *> id: l1c17_lock_mode_no_other_inert
      *> rules: [GR-12.4.5.9.4-3, GR-12.4.5.9.4-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.4.5.9.4 GR3 — NO OTHER makes LOCK MODE inert; GR8
      *> GR3: "If a physical file is open in the sharing with no other
      *>  mode, the LOCK MODE clause has no effect. Otherwise, the LOCK
      *>  MODE clause has the effects described in the General rules
      *>  that follow."
      *> GR8: "The setting of a record lock is part of the operation of
      *>  an I-O statement."
      *> cite.py --check 12.4.5.9.4 "If a physical file is open in the
      *>   sharing with no other mode, the LOCK MODE clause has no
      *>   effect." -> OK §2023:12.4.5.9.4 GR3
      *> cite.py --check 12.4.5.9.4 "The setting of a record lock is
      *>   part of the operation of an I-O statement."
      *>   -> OK §2023:12.4.5.9.4 GR8
      *> cite.py --check 12.4.5.9.4 "The implementor shall specify the
      *>   maximum number of record locks that may be held by a file
      *>   connector; that maximum shall be at least 15."
      *>   -> OK §2023:12.4.5.9.4 GR7
      *> cite.py --check 9.1.13.8 "The input-output statement is
      *>   unsuccessful because the statement requested a record lock,
      *>   but this file connector holds the maximum number of locks
      *>   allowed by this implementation." -> OK §2023:9.1.13.8 GR4
      *> cite.py --check 9.1.15 "The sharing with no other mode
      *>   specifies exclusive access to a physical file."
      *>   -> OK §2023:9.1.15 GR1
      *> Documented choice: docs/CONFORMANCE.md DOC-A.1-155, a file
      *> connector may hold at most 15 record locks; a statement that
      *> would obtain a 16th is unsuccessful with '54'.
      *>
      *> FN and FC carry the SAME LOCK MODE clause (MANUAL WITH LOCK ON
      *> MULTIPLE RECORDS) and execute the SAME 16 READ ... WITH LOCK
      *> statements on records 1..16.  Only their SHARING differs.
      *> LEG NO OTHER (FN): GR3 - the clause has no effect, so the
      *>   WITH LOCK phrases obtain no locks, the 15-lock ceiling is
      *>   never approached and all 16 READs succeed.
      *> LEG ALL OTHER (FC): the clause has effect (GR3 "Otherwise"),
      *>   GR7 multiple record locking: reads 1..15 each obtain a lock;
      *>   the 16th would exceed the connector maximum 15 and "is
      *>   unsuccessful" with '54' (§2023:9.1.13.8 GR4).
      *>   GR8: because setting the lock is PART OF the READ, the lock
      *>   exists as soon as FC's first READ completes - observer FO's
      *>   very next READ of record 1 is refused '51' (§2023:9.1.16) - and
      *>   the failure to set the 16th lock is the READ statement's
      *>   OWN I-O status, not a separate step's.
      *>
      *> DERIVED OUTPUT:
      *>   NOOTHER-OK=16 LAST=00   GR3: inert clause, no ceiling
      *>   GR8-FIRST=00 R001       FC's first READ WITH LOCK succeeds
      *>   GR8-OTHER=51            the lock is already set (GR8)
      *>   ALLOTHER-OK=15 LAST=54  GR7 ceiling reported by the READ
      *>                           itself (GR8); re-reading record 1
      *>                           re-locks a held record, which does
      *>                           not count again (DOC-A.1-155).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "L1C17C.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT FN ASSIGN TO "L1C17C.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K-N
               FILE STATUS IS ST-N
               SHARING WITH NO OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT FC ASSIGN TO "L1C17C.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K-C
               FILE STATUS IS ST-C
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT FO ASSIGN TO "L1C17C.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K-O
               FILE STATUS IS ST-O
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 S-REC PIC X(4).
       FD FN.
       01 N-REC PIC X(4).
       FD FC.
       01 C-REC PIC X(4).
       FD FO.
       01 O-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST-S PIC XX.
       01 ST-N PIC XX.
       01 ST-C PIC XX.
       01 ST-O PIC XX.
       01 K-N  PIC 9(4).
       01 K-C  PIC 9(4).
       01 K-O  PIC 9(4).
       01 I    PIC 99.
       01 OK-N PIC 99 VALUE 0.
       01 OK-C PIC 99 VALUE 0.
       01 LAST-N PIC XX.
       01 LAST-C PIC XX.
       01 NUM  PIC 999.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FS.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 16
               MOVE I TO NUM
               MOVE "R" TO S-REC (1:1)
               MOVE NUM TO S-REC (2:3)
               WRITE S-REC
           END-PERFORM.
           CLOSE FS.
      *> LEG NO OTHER: the LOCK MODE clause has no effect.
           OPEN I-O FN.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 16
               MOVE I TO K-N
               READ FN WITH LOCK
               IF ST-N = "00"
                   ADD 1 TO OK-N
               END-IF
               MOVE ST-N TO LAST-N
           END-PERFORM.
           DISPLAY "NOOTHER-OK=" OK-N " LAST=" LAST-N.
           CLOSE FN.
      *> LEG ALL OTHER: the same clause has effect.
           OPEN I-O FC.
           OPEN INPUT FO.
           MOVE 1 TO K-C.
           READ FC WITH LOCK.
           DISPLAY "GR8-FIRST=" ST-C " " C-REC.
           MOVE 1 TO K-O.
           READ FO.
           DISPLAY "GR8-OTHER=" ST-O.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 16
               MOVE I TO K-C
               READ FC WITH LOCK
               IF ST-C = "00"
                   ADD 1 TO OK-C
               END-IF
               MOVE ST-C TO LAST-C
           END-PERFORM.
           DISPLAY "ALLOTHER-OK=" OK-C " LAST=" LAST-C.
           CLOSE FO.
           CLOSE FC.
           GOBACK.
       END PROGRAM L1C17C.
      *>--- test
      *> id: l1_read_lock_mode_governs
      *> rules: [GR-12.4.5.9.4-4, GR-14.9.30.4-7, GR-14.9.30.4-11, GR-9.1.16-p1, GR-9.1.16-p2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.30.4 GR7 — "Whether record locking is in effect is
      *> determined by the rules specified in 12.4.5.9, LOCK MODE
      *> clause."  A pure delegation rule: the only thing it can be
      *> observed to do is make the READ's locking behaviour follow the
      *> file control entry, so the two legs below differ in NOTHING
      *> but the presence of the LOCK MODE clause.
      *> 12.4.5.9.4 GR1 a) "If the LOCK MODE clause is omitted from a
      *>   file control entry, ... If there is a SHARING clause in that
      *>   file control entry, no record locks are set by the execution of
      *>   I-O statements through the associated file connector."
      *> 12.4.5.9.4 GR4 "If the AUTOMATIC phrase is specified, the lock
      *>   mode is automatic.  Records are locked when any READ
      *>   statement is executed."
      *>
      *> LEG 1 (F1/F2, SHARING but no LOCK MODE).  F1 reads record 1
      *> WITH LOCK — §2023:14.9.30.3 SR4 permits the phrase precisely because
      *> automatic locking was NOT specified — and GR1a means no lock is
      *> set, so F2 reads the same record successfully ('00').
      *> ⛔ WHY "READ ONLY" AND NOT "ALL OTHER" ON LEG 1 — DO NOT
      *> "SIMPLIFY" THESE TWO SELECTS TO MATCH F3/F4.  §2023:14.9.27.3 SR8:
      *>   "When file-name-1 is not subject to an APPLY COMMIT clause,
      *>   then if the sharing phrase is omitted from the OPEN statement
      *>   and the ALL phrase is specified in the SHARING clause of the
      *>   file control entry for file-name-1 or if the ALL phrase is
      *>   specified on the OPEN statement, the LOCK MODE clause shall
      *>   be specified in the file control entry for file-name-1."
      *> LEG 1's whole point is a file control entry with NO LOCK MODE
      *> clause, so the ALL phrase is not available to it: SHARING WITH
      *> ALL OTHER here is non-conforming source and is rejected at the
      *> SELECT itself, before any OPEN is looked at (COBOL1512,
      *> DataBinder; see tests/conformance/negative/
      *> sharing-all-no-lockmode.cob, which carries no OPEN at all).
      *> Nor can an OPEN … SHARING WITH READ ONLY phrase rescue it —
      *> §2023:14.9.27.4 GR23 lets the phrase override the clause, but this
      *> build rejects the entry regardless.  SHARING WITH READ ONLY on
      *> the SELECT is therefore the only legal carrier, and it keeps
      *> every conjunct of the derivation — it is still "a SHARING
      *> clause in that file control entry" so §2023:12.4.5.9.4 GR1a applies
      *> verbatim, §2023:9.1.15 GR2 says of it "Record locks are in
      *> effect" and permits a second connector in INPUT mode (Table 19,
      *> read only/input × READ ONLY/INPUT = normal open) — and it does
      *> not name the ALL phrase, so SR8 never fires.  F3/F4 keep ALL
      *> OTHER legally: they carry LOCK MODE IS AUTOMATIC.
      *> LEG 2 (F3/F4, SHARING plus LOCK MODE IS AUTOMATIC).  F3's PLAIN
      *> read locks record 1 (GR4), so F4's read of it is refused with
      *> the record operation conflict status '51' (§2023:14.9.30.4 GR9,
      *> §2023:9.1.13.8) and no record is made available.
      *> R2='00' against R4='51' IS the delegation: identical
      *> statements, opposite outcomes, decided only by 12.4.5.9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RD07A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "l1rd07a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT F1 ASSIGN TO "l1rd07a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               FILE STATUS IS ST1
               SHARING WITH READ ONLY.
           SELECT F2 ASSIGN TO "l1rd07a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2
               FILE STATUS IS ST2
               SHARING WITH READ ONLY.
           SELECT F3 ASSIGN TO "l1rd07a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K3
               FILE STATUS IS ST3
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
           SELECT F4 ASSIGN TO "l1rd07a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K4
               FILE STATUS IS ST4
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 S-REC PIC X(4).
       FD F1.
       01 R1-REC PIC X(4).
       FD F2.
       01 R2-REC PIC X(4).
       FD F3.
       01 R3-REC PIC X(4).
       FD F4.
       01 R4-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST0 PIC XX.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       01 ST3 PIC XX.
       01 ST4 PIC XX.
       01 K1  PIC 9(4).
       01 K2  PIC 9(4).
       01 K3  PIC 9(4).
       01 K4  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> Seed two records through an ordinary, non-sharing connector.
           OPEN OUTPUT FS.
           MOVE "R001" TO S-REC.
           WRITE S-REC.
           MOVE "R002" TO S-REC.
           WRITE S-REC.
           CLOSE FS.
      *> LEG 1 - no LOCK MODE clause: 12.4.5.9.4 GR1 a), no locks are set.
           OPEN INPUT F1.
           OPEN INPUT F2.
           MOVE 1 TO K1.
           READ F1 WITH LOCK.
           DISPLAY "R1=" ST1 " " R1-REC.
           MOVE 1 TO K2.
           READ F2.
           DISPLAY "R2=" ST2 " " R2-REC.
           CLOSE F1.
           CLOSE F2.
      *> LEG 2 - LOCK MODE IS AUTOMATIC: 12.4.5.9.4 GR4, any READ locks.
           OPEN INPUT F3.
           OPEN INPUT F4.
           MOVE 1 TO K3.
           READ F3.
           DISPLAY "R3=" ST3 " " R3-REC.
           MOVE 1 TO K4.
           READ F4.
           DISPLAY "R4=" ST4.
           CLOSE F3.
           CLOSE F4.
           GOBACK.
       END PROGRAM L1RD07A.
      *>--- test
      *> id: l1c17_lock_mode_manual_explicit_only
      *> rules: [GR-12.4.5.9.4-5, GR-9.1.16-p1, GR-9.1.16-p3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.4.5.9.4 GR5 — MANUAL: locks only on explicit LOCK
      *> "If the MANUAL phrase is specified, the lock mode is manual.
      *>  Records locks are obtained only when the LOCK phrase is
      *>  explicitly specified on an I-O statement."
      *> cite.py --check 12.4.5.9.4 "Records locks are obtained only
      *>   when the LOCK phrase is explicitly specified on an I-O
      *>   statement." -> OK §2023:12.4.5.9.4 GR5
      *> cite.py --check 14.9.51.4 "If record locks have an effect for
      *>   the write file connector and the WITH LOCK phrase is
      *>   specified or implied, the record lock associated with the
      *>   record written is set when the execution of the WRITE
      *>   statement is successful." -> OK §2023:14.9.51.4 GR11
      *> cite.py --check 9.1.16 "While locked by a given file
      *>   connector, a record is not accessible to another file
      *>   connector" -> OK §2023:9.1.16
      *> A and B share one relative file, both SHARING WITH ALL OTHER
      *> ("Record locks are in effect", §2023:9.1.15 GR3) and both LOCK MODE
      *> IS MANUAL.  B performs each I-O statement twice: once without
      *> and once with the LOCK phrase.  A then reads the record B
      *> just touched; a lock held by B makes that READ fail '51'
      *> (§2023:9.1.16, §2023:9.1.13.8), no lock lets it succeed '00'.
      *> Both halves of GR5 are exercised, for READ and for WRITE:
      *>   "only when" -> an unphrased READ / WRITE sets no lock;
      *>   "explicitly specified" -> WITH LOCK does set one.
      *> Single record locking (GR6, no MULTIPLE): each B statement
      *> releases B's previous lock, so each A probe sees only the lock
      *> of the statement just before it.
      *>
      *> DERIVED OUTPUT:
      *>   B-READ1=00 R001   plain READ under MANUAL
      *>   A-READ1=00 R001   -> no lock was obtained (GR5 "only when")
      *>   B-READ3=00 R003   READ ... WITH LOCK
      *>   A-READ3=51        -> lock obtained, A refused
      *>   B-WRITE5=00       plain WRITE of new record 5
      *>   A-READ5=00 R005   -> no lock was obtained
      *>   B-WRITE6=00       WRITE ... WITH LOCK of new record 6
      *>   A-READ6=51        -> lock obtained (WRITE GR11), A refused
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "L1C17B.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT FA ASSIGN TO "L1C17B.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K-A
               FILE STATUS IS ST-A
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT FB ASSIGN TO "L1C17B.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K-B
               FILE STATUS IS ST-B
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 S-REC PIC X(4).
       FD FA.
       01 A-REC PIC X(4).
       FD FB.
       01 B-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST-S PIC XX.
       01 ST-A PIC XX.
       01 ST-B PIC XX.
       01 K-A  PIC 9(4).
       01 K-B  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FS.
           MOVE "R001" TO S-REC.
           WRITE S-REC.
           MOVE "R002" TO S-REC.
           WRITE S-REC.
           MOVE "R003" TO S-REC.
           WRITE S-REC.
           CLOSE FS.
           OPEN I-O FA.
           OPEN I-O FB.
      *> READ without the LOCK phrase: no lock.
           MOVE 1 TO K-B.
           READ FB.
           DISPLAY "B-READ1=" ST-B " " B-REC.
           MOVE 1 TO K-A.
           READ FA.
           DISPLAY "A-READ1=" ST-A " " A-REC.
      *> READ with the LOCK phrase: lock.
           MOVE 3 TO K-B.
           READ FB WITH LOCK.
           DISPLAY "B-READ3=" ST-B " " B-REC.
           MOVE 3 TO K-A.
           READ FA.
           DISPLAY "A-READ3=" ST-A.
      *> WRITE without the LOCK phrase: no lock.
           MOVE 5 TO K-B.
           MOVE "R005" TO B-REC.
           WRITE B-REC.
           DISPLAY "B-WRITE5=" ST-B.
           MOVE 5 TO K-A.
           READ FA.
           DISPLAY "A-READ5=" ST-A " " A-REC.
      *> WRITE with the LOCK phrase: lock.
           MOVE 6 TO K-B.
           MOVE "R006" TO B-REC.
           WRITE B-REC WITH LOCK.
           DISPLAY "B-WRITE6=" ST-B.
           MOVE 6 TO K-A.
           READ FA.
           DISPLAY "A-READ6=" ST-A.
           CLOSE FB.
           CLOSE FA.
           GOBACK.
       END PROGRAM L1C17B.
      *>--- test
      *> id: pb338_read_releases_prior_lock
      *> rules: [GR-12.4.5.9.4-6, GR-14.9.30.4-11, GR-9.1.16-p2]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.30.4 GR11a — "If single record locking is specified
      *> for the file connector associated with file-name-1, any prior
      *> record lock associated with that file connector is released BY
      *> THE EXECUTION OF THE READ STATEMENT."  §2023:12.4.5.9.4 GR6 states
      *> the same rule for every verb: "Execution of any I-O statement
      *> except START releases any previously locked record in that file
      *> for that file connector."
      *>
      *> THE RULE IS TIED TO EXECUTION, NOT TO SUCCESS, and the standard
      *> qualifies DELIBERATELY in the very same general rule where it
      *> means to: GR11 b) releases "at the completion of the SUCCESSFUL
      *> execution of the READ statement", GR11 c) and d) speak of "a
      *> SUCCESSFULLY ACCESSED record".  GR11 a) carries no such
      *> qualifier.  An at end READ is an executed I-O statement, so it
      *> releases (kb/Work PB338).
      *>
      *> THE SUBJECT.  Three legs, one per ORGANIZATION — record
      *> sequential, relative and indexed — differing in NOTHING but the
      *> ORGANIZATION clause.  Three records; two connectors A and C on
      *> one physical file, both SHARING WITH ALL OTHER and LOCK MODE IS
      *> MANUAL, which §2023:12.4.5.9.4 GR6 makes SINGLE record locking (the
      *> LOCK ON phrase omitted).
      *>
      *> A1..A3 are three READ ... WITH LOCK.  Under single record
      *> locking each releases the one before it, so after A3 the
      *> connector holds exactly ONE lock: the THIRD record's.
      *>
      *> C1..C3 walk the same file through the other connector.  C3 is
      *> the CONTROL: the third record is locked by another file
      *> connector, so §2023:14.9.30.4 GR9 + §2023:9.1.13.8 GR1 make it '51'
      *> and GR10 a) leaves C's file position indicator unchanged.
      *>
      *> A4 is the SUBJECT.  It is a plain READ that finds no next
      *> record: §2023:14.9.30.4 GR24 sets '10' and "When the at end
      *> condition exists, execution of the READ statement is
      *> unsuccessful."  GR11 a) fires anyway, so A's lock on the third
      *> record is gone.
      *>
      *> C4 proves both halves at once: it is the SAME statement as C3
      *> and it now answers '00' with the third record — the lock was
      *> released by A's FAILING read (GR11 a), and C could still reach
      *> that record because its own '51' had not moved its position
      *> (GR10 a).
      *>
      *> EXPECTED, derived before it was observed:
      *>   ?-A3=00 CCCCC, ?-C3=51, ?-A4=10, ?-C4=00 CCCCC  (?=S/R/I)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB338REL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEED-S ASSIGN TO "pb338rel-s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT SA ASSIGN TO "pb338rel-s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS STSA
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT SC ASSIGN TO "pb338rel-s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS STSC
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT SEED-R ASSIGN TO "pb338rel-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT RA ASSIGN TO "pb338rel-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS KRA
               FILE STATUS IS STRA
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT RC ASSIGN TO "pb338rel-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS KRC
               FILE STATUS IS STRC
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT SEED-I ASSIGN TO "pb338rel-i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS I-KEY
               FILE STATUS IS ST0.
           SELECT IA ASSIGN TO "pb338rel-i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IA-KEY
               FILE STATUS IS STIA
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT IC ASSIGN TO "pb338rel-i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IC-KEY
               FILE STATUS IS STIC
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD SEED-S.
       01 SS-REC PIC X(5).
       FD SA.
       01 SA-REC PIC X(5).
       FD SC.
       01 SC-REC PIC X(5).
       FD SEED-R.
       01 RS-REC PIC X(5).
       FD RA.
       01 RA-REC PIC X(5).
       FD RC.
       01 RC-REC PIC X(5).
       FD SEED-I.
       01 IS-REC.
          05 I-KEY  PIC X(2).
          05 I-DATA PIC X(5).
       FD IA.
       01 IA-REC.
          05 IA-KEY  PIC X(2).
          05 IA-DATA PIC X(5).
       FD IC.
       01 IC-REC.
          05 IC-KEY  PIC X(2).
          05 IC-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST0  PIC XX.
       01 STSA PIC XX.
       01 STSC PIC XX.
       01 STRA PIC XX.
       01 STRC PIC XX.
       01 STIA PIC XX.
       01 STIC PIC XX.
       01 KRA  PIC 9(4).
       01 KRC  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM SEED-SEQUENTIAL.
           PERFORM LEG-SEQUENTIAL.
           PERFORM SEED-RELATIVE.
           PERFORM LEG-RELATIVE.
           PERFORM SEED-INDEXED.
           PERFORM LEG-INDEXED.
           GOBACK.

       SEED-SEQUENTIAL.
           OPEN OUTPUT SEED-S.
           MOVE "AAAAA" TO SS-REC.
           WRITE SS-REC.
           MOVE "BBBBB" TO SS-REC.
           WRITE SS-REC.
           MOVE "CCCCC" TO SS-REC.
           WRITE SS-REC.
           CLOSE SEED-S.

       LEG-SEQUENTIAL.
           OPEN I-O SA.
           OPEN I-O SC.
           READ SA WITH LOCK.
           READ SA WITH LOCK.
           READ SA WITH LOCK.
           DISPLAY "S-A3=" STSA " " SA-REC.
           READ SC.
           READ SC.
           READ SC.
           DISPLAY "S-C3=" STSC.
           READ SA.
           DISPLAY "S-A4=" STSA.
           READ SC.
           DISPLAY "S-C4=" STSC " " SC-REC.
           CLOSE SA.
           CLOSE SC.

       SEED-RELATIVE.
           OPEN OUTPUT SEED-R.
           MOVE "AAAAA" TO RS-REC.
           WRITE RS-REC.
           MOVE "BBBBB" TO RS-REC.
           WRITE RS-REC.
           MOVE "CCCCC" TO RS-REC.
           WRITE RS-REC.
           CLOSE SEED-R.

       LEG-RELATIVE.
           OPEN I-O RA.
           OPEN I-O RC.
           READ RA WITH LOCK.
           READ RA WITH LOCK.
           READ RA WITH LOCK.
           DISPLAY "R-A3=" STRA " " RA-REC.
           READ RC.
           READ RC.
           READ RC.
           DISPLAY "R-C3=" STRC.
           READ RA.
           DISPLAY "R-A4=" STRA.
           READ RC.
           DISPLAY "R-C4=" STRC " " RC-REC.
           CLOSE RA.
           CLOSE RC.

       SEED-INDEXED.
           OPEN OUTPUT SEED-I.
           MOVE "K1" TO I-KEY.
           MOVE "AAAAA" TO I-DATA.
           WRITE IS-REC.
           MOVE "K2" TO I-KEY.
           MOVE "BBBBB" TO I-DATA.
           WRITE IS-REC.
           MOVE "K3" TO I-KEY.
           MOVE "CCCCC" TO I-DATA.
           WRITE IS-REC.
           CLOSE SEED-I.

       LEG-INDEXED.
           OPEN I-O IA.
           OPEN I-O IC.
           READ IA WITH LOCK.
           READ IA WITH LOCK.
           READ IA WITH LOCK.
           DISPLAY "I-A3=" STIA " " IA-DATA.
           READ IC.
           READ IC.
           READ IC.
           DISPLAY "I-C3=" STIC.
           READ IA.
           DISPLAY "I-A4=" STIA.
           READ IC.
           DISPLAY "I-C4=" STIC " " IC-DATA.
           CLOSE IA.
           CLOSE IC.
       END PROGRAM PB338REL.
      *>--- test
      *> id: l1c17-lock-multiple-access-omitted
      *> rules: [SR-12.4.5.9.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:12.4.5.9.3 SR2 — MULTIPLE vs ACCESS omitted
      *> "The MULTIPLE phrase shall not be specified for a file
      *>  described with sequential organization or sequential access
      *>  mode."
      *> cite.py --check 12.4.5.9.3 "The MULTIPLE phrase shall not be
      *>   specified for a file described with sequential organization
      *>   or sequential access mode." -> OK §2023:12.4.5.9.3 SR2
      *> cite.py --check 12.4.5.5.3 "If the ACCESS MODE clause is not
      *>   specified, sequential access is assumed."
      *>   -> OK §2023:12.4.5.5.3 GR1
      *> No ACCESS MODE clause is written, so the access mode is
      *> sequential by default and SR2 applies.
      *> The file is INDEXED (not sequential organization), so the
      *> only reason for rejection is the implied sequential access
      *> mode.
      *> Everything else is legal: SHARING WITH ALL OTHER with a LOCK
      *> MODE clause present (§2023:14.9.27.3 SR8 satisfied).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "L1C17E.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS R-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY  PIC X(4).
          05 R-DATA PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: l1c17-lock-multiple-access-sequential
      *> rules: [SR-12.4.5.9.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:12.4.5.9.3 SR2 — MULTIPLE vs ACCESS SEQUENTIAL
      *> "The MULTIPLE phrase shall not be specified for a file
      *>  described with sequential organization or sequential access
      *>  mode."
      *> cite.py --check 12.4.5.9.3 "The MULTIPLE phrase shall not be
      *>   specified for a file described with sequential organization
      *>   or sequential access mode." -> OK §2023:12.4.5.9.3 SR2
      *> The file is INDEXED (not sequential organization), so the
      *> only reason for rejection is the explicit
      *> ACCESS MODE IS SEQUENTIAL.
      *> Everything else is legal: SHARING WITH ALL OTHER with a LOCK
      *> MODE clause present (§2023:14.9.27.3 SR8 satisfied).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "L1C17D.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS R-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY  PIC X(4).
          05 R-DATA PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
