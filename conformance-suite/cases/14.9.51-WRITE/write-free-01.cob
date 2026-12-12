*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1880_write_with_lock_under_permanent_error
*> rules: [DOC-A.1-105, GR-14.9.51.4-11]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:9.1.13.1: a permanent error "remains in effect for all subsequent input-output operations on the
      *> file unless an implementor-defined technique is invoked" (Annex A.1 item 105; this processor's technique is CLOSE,
      *> docs/CONFORMANCE.md DOC-A.1-105). A WRITE ... WITH LOCK is one of those operations, and the lock it requests is
      *> set only "when the execution of the WRITE statement is successful" (§2023:14.9.51.4 GR11), so a WRITE WITH LOCK that
      *> the condition in effect refuses must (1) answer the status that began it, (2) store nothing, and (3) lock nothing.
      *> The permanent error is made the portable way: a random WRITE with relative key 0 answers '34' (§2023:14.9.51.4 GR29b.
      *>   F   FILE STATUS FS, locks MANUAL WITH LOCK ON MULTIPLE RECORDS, SHARING WITH ALL OTHER; F2 is another file
      *>       connector on the same physical file (the observer) that holds record 1 ("AAAA").
      *>   W0  WRITE key 0 WITH LOCK                 -> '34' (the producer; INVALID KEY does not apply to a '34')
      *>   W1  WRITE key 1 WITH LOCK                 -> '34'. On a healthy connector it is '22' (key 1 exists): the status
      *>       is the condition in effect, not the statement's own; no lock on record 1 is taken.
      *>   W2  WRITE key 2 WITH LOCK                 -> '34'. On a healthy connector it is '00' and locks record 2.
      *>   O1  F2 READ record 1 WITH LOCK            -> '00': F holds no lock on record 1 (a lock set while failing would
      *>       be '51', the record operation conflict of §2023:9.1.13.1)
      *>   O2  F2 READ record 2                      -> '23': the stuck WRITE stored nothing
      *>   CLOSE ends the condition; OPEN I-O; WRITE key 2 WITH LOCK -> '00' (the same statement now succeeds), and
      *>   O3  F2 READ record 2 WITH LOCK            -> '51': F's WITH LOCK does lock in this configuration, so the
      *>       absences above are the condition's doing and nothing else.
      *> No INVALID KEY or NOT INVALID KEY phrase runs for a '34' (§2023:9.1.13.1: for a fatal condition "Any NOT AT END or
      *> NOT INVALID KEY phrase specified for that statement is ignored"; '34' is a permanent error, §2023:9.1.13.6, not an invalid key condition, §2023:9.1.13.5).
      *>   H   no FILE STATUS clause, a USE procedure for the file: the declarative runs for the producing WRITE and again
      *>       for the one the condition refuses, and execution continues (DOC-A.1-103).
      *> WHY EACH LEG CAN FAIL: a replay that did not cover the WITH LOCK path would answer '22' at W1 and '00' at W2,
      *> store record 2 (O2 '00'), and a lock it set while failing on record 1 would turn O1 into '51'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1880WL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1880wl.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               SHARING WITH ALL OTHER
               FILE STATUS IS FS.
           SELECT F2 ASSIGN TO "pb1880wl.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK2
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               SHARING WITH ALL OTHER
               FILE STATUS IS FS2.
           SELECT H ASSIGN TO "pb1880wlh.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKH
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               SHARING WITH ALL OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R  PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  H.
       01  HR PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS  PIC XX.
       01  FS2 PIC XX.
       01  RK  PIC 9(4).
       01  RK2 PIC 9(4).
       01  RKH PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-H SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON H.
       USE-H-P.
           DISPLAY "USE-H".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F2.
           MOVE 1 TO RK2.
           MOVE "AAAA" TO R2.
           WRITE R2.
           CLOSE F2.
           OPEN I-O F.
           OPEN I-O F2.
           MOVE 0 TO RK.
           MOVE "BBBB" TO R.
           WRITE R WITH LOCK
               INVALID KEY DISPLAY "W0 IK"
               NOT INVALID KEY DISPLAY "W0 NIK"
           END-WRITE.
           DISPLAY "W0 " FS.
           MOVE 1 TO RK.
           WRITE R WITH LOCK
               INVALID KEY DISPLAY "W1 IK"
               NOT INVALID KEY DISPLAY "W1 NIK"
           END-WRITE.
           DISPLAY "W1 " FS.
           MOVE 2 TO RK.
           WRITE R WITH LOCK
               INVALID KEY DISPLAY "W2 IK"
               NOT INVALID KEY DISPLAY "W2 NIK"
           END-WRITE.
           DISPLAY "W2 " FS.
           MOVE 1 TO RK2.
           READ F2 WITH LOCK.
           DISPLAY "O1 " FS2.
           MOVE 2 TO RK2.
           READ F2.
           DISPLAY "O2 " FS2.
           CLOSE F.
           DISPLAY "CLOSE " FS.
           OPEN I-O F.
           MOVE 2 TO RK.
           WRITE R WITH LOCK.
           DISPLAY "W2B " FS.
           MOVE 2 TO RK2.
           READ F2 WITH LOCK.
           DISPLAY "O3 " FS2.
           CLOSE F.
           CLOSE F2.
           OPEN OUTPUT H.
           MOVE 0 TO RKH.
           MOVE "CCCC" TO HR.
           WRITE HR WITH LOCK.
           MOVE 2 TO RKH.
           WRITE HR WITH LOCK.
           DISPLAY "H-DONE".
           CLOSE H.
           GOBACK.
END PROGRAM PB1880WL.
*>--- test
*> id: pb1189-advancing-mnemonic-lines
*> rules: [FMT-14.9.51.2]
*> portable: unverified
*>---
      *> kb/Work PB1189 - ISO 14.9.51.2 Format 1 prints the ADVANCING operand as two alternatives:
      *> { identifier-2 | integer-1 } [ LINE | LINES ]  and  { mnemonic-name-1 | PAGE }  (cite.py: OK
      *> 14.9.51.2). LINE / LINES belong to the count alternative only, so `mnemonic-name-1 LINES` is no
      *> WRITE statement - exactly as `AFTER ADVANCING PAGE LINES` is not. The word used to be dropped in
      *> silence and this program compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1031GPB1189NEG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-OF-FORM.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "w1031gpb1189.dat".
       DATA DIVISION.
       FILE SECTION.
       FD PRT.
       01 PRT-REC PIC X(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT.
           MOVE "WXYZ" TO PRT-REC.
           WRITE PRT-REC AFTER ADVANCING TOP-OF-FORM LINES.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
*>--- test
*> id: pb2499-write-mnemonic-qualified
*> rules: [FMT-14.9.51.2]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.51.2 Format 1: ... ADVANCING { mnemonic-name-1 | PAGE }. A mnemonic-name "identifies an implementor-defined
      *> device-name, feature-name, or switch-name" (§2023:8.3.2.2.16): a word with no data description, so it
      *> takes no subscript or reference modification, and no qualified format of §2023:8.4.2.2.2 names one.
      *> MYTOP written with a qualifier is no WRITE statement at any edition. COBOL2269 (kb/Work PB2499).
      *> The slot shares identifier-2's dataReference, so the binder refuses the suffix by name; it used
      *> to miss the mnemonic and report the declared name as 'not defined' (COBOL1639).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2499WQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS MYTOP.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "PB2499WQ.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF.
       01 PR PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MP.
           OPEN OUTPUT PRTF.
           WRITE PR FROM WS-X AFTER ADVANCING MYTOP OF WS-G.
           CLOSE PRTF.
           STOP RUN.
*>--- test
*> id: pb2499-write-mnemonic-refmod
*> rules: [FMT-14.9.51.2]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.51.2 Format 1: ... ADVANCING { mnemonic-name-1 | PAGE }. A mnemonic-name "identifies an implementor-defined
      *> device-name, feature-name, or switch-name" (§2023:8.3.2.2.16): a word with no data description, so it
      *> takes no subscript or reference modification, and no qualified format of §2023:8.4.2.2.2 names one.
      *> MYTOP written with a reference modification is no WRITE statement at any edition. COBOL2269 (kb/Work PB2499).
      *> The slot shares identifier-2's dataReference, so the binder refuses the suffix by name; it used
      *> to miss the mnemonic and report the declared name as 'not defined' (COBOL1639).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2499WR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS MYTOP.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "PB2499WR.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF.
       01 PR PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MP.
           OPEN OUTPUT PRTF.
           WRITE PR FROM WS-X AFTER ADVANCING MYTOP (1:1).
           CLOSE PRTF.
           STOP RUN.
*>--- test
*> id: pb2499-write-mnemonic-subscript
*> rules: [FMT-14.9.51.2]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.51.2 Format 1: ... ADVANCING { mnemonic-name-1 | PAGE }. A mnemonic-name "identifies an implementor-defined
      *> device-name, feature-name, or switch-name" (§2023:8.3.2.2.16): a word with no data description, so it
      *> takes no subscript or reference modification, and no qualified format of §2023:8.4.2.2.2 names one.
      *> MYTOP written with a subscript is no WRITE statement at any edition. COBOL2269 (kb/Work PB2499).
      *> The slot shares identifier-2's dataReference, so the binder refuses the suffix by name; it used
      *> to miss the mnemonic and report the declared name as 'not defined' (COBOL1639).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2499WS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS MYTOP.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "PB2499WS.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF.
       01 PR PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MP.
           OPEN OUTPUT PRTF.
           WRITE PR FROM WS-X AFTER ADVANCING MYTOP (1).
           CLOSE PRTF.
           STOP RUN.
*>--- test
*> id: pb2650-write-from-literal-85
*> rules: [FMT-14.9.51.2]
*> portable: unverified
*>---
      *> kb/Work PB2650 -- WRITE record-name-1 FROM literal-1 below the
      *> edition that introduced the literal operand. ISO 1989:2023
      *> 14.9.51.2 prints FROM { identifier-1 | literal-1 }; X3.23-1985
      *> prints FROM identifier-1 only, so at COBOL-85 the literal sender
      *> is refused by the FROM-phrase edition gate (construct
      *> from-literal-2002, COBOL0871) - the gate RELEASE already had
      *> and WRITE lacked. The positive is 2002/pb2650_from_literal. The
      *> same program with FROM W-REC (an identifier) compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2650W.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb2650w.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-REC PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           WRITE F-REC FROM "HELLO".
           CLOSE F.
           STOP RUN.
*>--- test
*> id: pb5579_write_file_indexed_relative
*> rules: [FMT-14.9.51.2, SR-14.9.51.3-7, GR-14.9.51.4-8]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB5579 - WRITE FILE file-name-1 FROM ... on an INDEXED and a RELATIVE file, the printed Format 2
*> (random) of §2002:14.8.47.1 and §2023:14.9.51.2, which carries the same `{ record-name-1 | FILE file-name-1 }`
*> choice as Format 1.
*> THE RULES (cite.py --check, each OK):
*>   §2002:14.8.47.2 SR3 "If the organization of the write file is indexed or relative, format 2 shall be
*>     specified." - so the FILE phrase is admitted with the INVALID KEY phrases here.
*>   §2002:14.8.47.3 GR5 "The result of execution of a WRITE statement with the FILE phrase is equivalent to the
*>     execution of the following in the order specified: ... MOVE identifier-1 TO implicit-record-1 ... WRITE
*>     implicit-record-1" - the record released is the FROM operand under its own description (a literal-1:
*>     the class, category, usage and length of the literal).
*>   §2002:14.8.47.3 GR37 (indexed) and GR29 (relative): "The invalid key condition exists under the following
*>     circumstances" - among them a WRITE of a prime record key (an RRN) already present in the file: I-O status 22.
*> EXPECTED: the indexed file's record is the 8 characters "ABC12345" (key = positions 1-3), so a READ of key ABC
*> returns it; the second WRITE of the same key gives status 22 and runs the INVALID KEY imperative; the relative
*> record 3 is written once (00) and the second write of record 3 gives 22 / INVALID KEY. Each leg can fail: a
*> record built from the largest record view instead of the operand would not carry the key "ABC".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5579WI.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FI ASSIGN TO "pb5579wi.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC RECORD KEY IS KEY1
        FILE STATUS IS FS.
    SELECT FR ASSIGN TO "pb5579wr.dat" ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM RELATIVE KEY IS RK
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD FI.
01 RI.
   05 KEY1 PIC X(3).
   05 DAT1 PIC X(5).
FD FR.
01 RR PIC X(8).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 RK PIC 9(3).
01 W8 PIC X(8) VALUE "ABC12345".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT FI.
    WRITE FILE FI FROM W8
        INVALID KEY DISPLAY "FI invalid " FS
        NOT INVALID KEY DISPLAY "FI written " FS
    END-WRITE.
    WRITE FILE FI FROM W8
        INVALID KEY DISPLAY "FI invalid " FS
        NOT INVALID KEY DISPLAY "FI written " FS
    END-WRITE.
    CLOSE FI.
    OPEN INPUT FI.
    MOVE "ABC" TO KEY1.
    READ FI.
    DISPLAY "FI read " FS " " RI.
    CLOSE FI.
    OPEN OUTPUT FR.
    MOVE 3 TO RK.
    WRITE FILE FR FROM "REL-REC3"
        INVALID KEY DISPLAY "FR invalid " FS
        NOT INVALID KEY DISPLAY "FR written " FS
    END-WRITE.
    MOVE 3 TO RK.
    WRITE FILE FR FROM W8
        INVALID KEY DISPLAY "FR invalid " FS
        NOT INVALID KEY DISPLAY "FR written " FS
    END-WRITE.
    CLOSE FR.
    OPEN INPUT FR.
    MOVE 3 TO RK.
    READ FR.
    DISPLAY "FR read " FS " " RR.
    CLOSE FR.
    GOBACK.
END PROGRAM PB5579WI.
*>--- test
*> id: pb5579_write_file_sequential
*> rules: [FMT-14.9.51.2, SR-14.9.51.3-7, SR-14.9.51.3-10, GR-14.9.51.4-8, SR-13.4.5.3-3, SR-14.9.51.3-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB5579 - WRITE FILE file-name-1 FROM { identifier-1 | literal-1 }, the FILE alternative of the WRITE
*> statement (Annex A.4.13 item 2; required from COBOL-2002, §2002:3.1.1).
*> THE RULE (cite.py --check, each OK):
*>   §2002:14.8.47.3 GR5 "The result of execution of a WRITE statement with the FILE phrase is equivalent to the
*>     execution of the following in the order specified: MOVE identifier-1 TO implicit-record-1 or MOVE literal-1
*>     TO implicit-record-1 ... WRITE implicit-record-1 where implicit-record-1 refers to the record area for
*>     file-name-1 and is treated: a) when identifier-1 references an intrinsic function, as though implicit-record-1
*>     were a record description entry subordinate to the file description entry having the same class, category,
*>     usage, and length as the returned value of the intrinsic function, or b) when identifier-1 does not
*>     reference an intrinsic function, as though implicit-record-1 were a record description entry subordinate to
*>     the file description entry having the same description as identifier-1, or c) when literal-1 is specified, as
*>     though implicit-record-1 were a record description entry subordinate to the file description entry having
*>     the same class, category, usage, and length as literal-1" (§2023:14.9.51.4 GR8 states the same).
*> So the record released is the FROM operand under its own description, whatever the FD's record descriptions
*> are: here the FD has NONE (§2023:13.4.5.3 SR3b - "a FILE phrase specifying file-name-1 and the FROM phrase
*> shall be specified on all WRITE and REWRITE statements associated with the file"), and READ ... INTO (SR3 c))
*> is how the program sees the records back.
*> EXPECTED, from GR5: the file holds four 10-byte records - the 10 characters of W1, the group W2 as its
*> storage (4 DISPLAY digits then 6 characters), the 10-character literal, and the 10-character value of the
*> function UPPER-CASE. Each WRITE ends with I-O status 00 (the FILE STATUS item), and READ INTO returns them.
*> Each leg can fail: a whole-record-area write (the pre-PB5579 arm) would carry the area's stale content, not
*> the operand; a refused FILE phrase would end the compile with COBOL1706's successor, COBOL0900 at 85 only.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5579WS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb5579ws.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F RECORD CONTAINS 10 CHARACTERS.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 W1 PIC X(10) VALUE "ABCDEFGHIJ".
01 W2.
   05 N1 PIC 9(4) VALUE 1234.
   05 C1 PIC X(6) VALUE "XYZXYZ".
01 BUF PIC X(10).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    WRITE FILE F FROM W1.
    DISPLAY "W1 " FS.
    WRITE FILE F FROM W2.
    DISPLAY "W2 " FS.
    WRITE FILE F FROM "LITERAL-10".
    DISPLAY "LIT " FS.
    WRITE FILE F FROM FUNCTION UPPER-CASE("function10").
    DISPLAY "FUN " FS.
    CLOSE F.
    OPEN INPUT F.
    PERFORM 4 TIMES
        READ F INTO BUF
        DISPLAY "[" BUF "] " FS
    END-PERFORM.
    CLOSE F.
    GOBACK.
END PROGRAM PB5579WS.
*>--- test
*> id: pb739_shared_extend_write_2002
*> rules: [GR-14.9.51.4-12, GR-14.9.51.4-19, GR-14.9.51.4-31]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB739E02.
      *> kb/Work PB739 at the COBOL-2002 FLOOR - two file connectors
      *> extending ONE shared physical file, interleaved WRITE by WRITE.
      *>
      *> The full matrix is 2023/pb739_shared_extend_write; this is the
      *> subset the edition floor admits, and the split is a fact about
      *> the constructs rather than a convenience: ORGANIZATION IS LINE
      *> SEQUENTIAL is COBOL-2023 (12.4.5.10.3 GR2; kb/Work PB688) while
      *> SHARING and LOCK MODE are COBOL-2002. What survives here is
      *> record sequential FIXED width, record sequential RECORD VARYING,
      *> the LOCK MODE-clause-plus-OPEN-phrase spelling, the exclusive control, and
      *> the RELATIVE and INDEXED organizations.
      *>
      *> THE RULES. 14.9.51.4 GR19: "If two or more file connectors for a
      *> sequential file add records by sharing the physical file after
      *> opening it in extend mode, the added records follow the records
      *> present in the physical file when it was opened, but are
      *> otherwise in an undefined order." GR12: "The successful execution
      *> of a WRITE statement releases a logical record to the operating
      *> environment." Both added records shall be in the file; only their
      *> relative ORDER is undefined, and the order printed below is this
      *> compiler's determinate choice inside that latitude (GR12 releases
      *> each record at its own WRITE, so they land in statement order).
      *> 9.1.15 3) makes the shape legal and 14.9.27.4 Table 19 makes
      *> ALL OTHER/EXTEND against ALL OTHER/EXTEND a Normal open.
      *>
      *> RELATIVE. 14.9.51.4 GR29 a): the extend release is "one greater
      *> than the highest relative record number existing in the physical
      *> file", and "If the physical file is shared and the open mode is
      *> extend, the record numbers are not necessarily consecutive" -
      *> the number is read from the file AT THE RELEASE, so A gets 0002
      *> over a file holding RRN 1 and B gets 0003 once A has released.
      *> GR31 says the same from the other side.
      *>
      *> INDEXED. 14.9.51.4 GR38 measures the extend high key "when it was
      *> opened THROUGH THAT FILE CONNECTOR", so B - opened when the file
      *> held only K002 - may release K004 after A has released K006.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "pb739f2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT FA ASSIGN TO "pb739f2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT FB ASSIGN TO "pb739f2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
           SELECT VS ASSIGN TO "pb739v2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT VA ASSIGN TO "pb739v2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT VB ASSIGN TO "pb739v2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
      *> LOCK MODE clause and NO SHARING clause in the file control entry.
      *> RE-DERIVED BY kb/Work PB322: a LOCK MODE clause is not a sharing
      *> specification (9.1.15), so without more these two connectors would
      *> hold SHARING WITH NO OTHER (OPEN EXTEND's implementor default) and
      *> the second OPEN would be refused '61'. The OPENs below carry the
      *> SHARING WITH ALL OTHER phrase (14.9.27.4 GR23: the phrase gives the
      *> sharing mode when the entry has none; 14.9.27.3 SR8 is satisfied by
      *> the entry's LOCK MODE clause), so the append discipline still
      *> keys on the posture of a connector whose entry wrote no SHARING.
           SELECT KS ASSIGN TO "pb739k2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT KA ASSIGN TO "pb739k2.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT KB ASSIGN TO "pb739k2.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
      *> the control: ONE exclusive connector, TWO writes
           SELECT NS ASSIGN TO "pb739n2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT NA ASSIGN TO "pb739n2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS ST-A.
           SELECT RS ASSIGN TO "pb739r2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK-S
               FILE STATUS IS ST-S.
           SELECT RA ASSIGN TO "pb739r2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK-A
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT RB ASSIGN TO "pb739r2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK-B
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
           SELECT XS ASSIGN TO "pb739x2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XS-KEY
               FILE STATUS IS ST-S.
           SELECT XA ASSIGN TO "pb739x2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XA-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT XB ASSIGN TO "pb739x2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XB-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 FS-REC PIC X(4).
       FD FA.
       01 FA-REC PIC X(4).
       FD FB.
       01 FB-REC PIC X(4).
       FD VS RECORD IS VARYING IN SIZE FROM 3 TO 8
              DEPENDING ON V-LEN.
       01 VS-REC PIC X(8).
       FD VA RECORD IS VARYING IN SIZE FROM 3 TO 8
              DEPENDING ON V-LEN.
       01 VA-REC PIC X(8).
       FD VB RECORD IS VARYING IN SIZE FROM 3 TO 8
              DEPENDING ON V-LEN.
       01 VB-REC PIC X(8).
       FD KS.
       01 KS-REC PIC X(4).
       FD KA.
       01 KA-REC PIC X(4).
       FD KB.
       01 KB-REC PIC X(4).
       FD NS.
       01 NS-REC PIC X(4).
       FD NA.
       01 NA-REC PIC X(4).
       FD RS.
       01 RS-REC PIC X(4).
       FD RA.
       01 RA-REC PIC X(4).
       FD RB.
       01 RB-REC PIC X(4).
       FD XS.
       01 XS-REC.
          05 XS-KEY PIC X(4).
          05 XS-VAL PIC X(4).
       FD XA.
       01 XA-REC.
          05 XA-KEY PIC X(4).
          05 XA-VAL PIC X(4).
       FD XB.
       01 XB-REC.
          05 XB-KEY PIC X(4).
          05 XB-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST-S PIC XX.
       01 ST-A PIC XX.
       01 ST-B PIC XX.
       01 RK-S PIC 9(4).
       01 RK-A PIC 9(4).
       01 RK-B PIC 9(4).
       01 V-LEN PIC 9(4).
       01 N     PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM FIXED-CASE
           PERFORM VARY-CASE
           PERFORM LOCKMODE-CASE
           PERFORM EXCLUSIVE-CASE
           PERFORM RELATIVE-CASE
           PERFORM INDEXED-CASE
           GOBACK.

       FIXED-CASE.
           OPEN OUTPUT FS
           MOVE "SEED" TO FS-REC
           WRITE FS-REC
           CLOSE FS
           OPEN EXTEND FA
           OPEN EXTEND FB
           DISPLAY "F-EXT A=" ST-A " B=" ST-B
           MOVE "AAAA" TO FA-REC
           WRITE FA-REC
           MOVE "BBBB" TO FB-REC
           WRITE FB-REC
           DISPLAY "F-W A=" ST-A " B=" ST-B
           CLOSE FA
           CLOSE FB
           MOVE 0 TO N
           OPEN INPUT FS
           PERFORM UNTIL 1 = 2
             READ FS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "F-R" N "=" FS-REC
           END-PERFORM
           CLOSE FS
           DISPLAY "F-COUNT=" N.

       VARY-CASE.
           OPEN OUTPUT VS
           MOVE "SEED" TO VS-REC
           MOVE 4 TO V-LEN
           WRITE VS-REC
           CLOSE VS
           OPEN EXTEND VA
           OPEN EXTEND VB
           DISPLAY "V-EXT A=" ST-A " B=" ST-B
           MOVE "AAAA" TO VA-REC
           MOVE 4 TO V-LEN
           WRITE VA-REC
           MOVE "BBBBB" TO VB-REC
           MOVE 5 TO V-LEN
           WRITE VB-REC
           DISPLAY "V-W A=" ST-A " B=" ST-B
           CLOSE VA
           CLOSE VB
           MOVE 0 TO N
           OPEN INPUT VS
           PERFORM UNTIL 1 = 2
             READ VS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "V-R" N "=" V-LEN " " VS-REC
           END-PERFORM
           CLOSE VS
           DISPLAY "V-COUNT=" N.

       LOCKMODE-CASE.
           OPEN OUTPUT KS
           MOVE "SEED" TO KS-REC
           WRITE KS-REC
           CLOSE KS
           OPEN EXTEND SHARING WITH ALL OTHER KA
           OPEN EXTEND SHARING WITH ALL OTHER KB
           DISPLAY "K-EXT A=" ST-A " B=" ST-B
           MOVE "AAAA" TO KA-REC
           WRITE KA-REC
           MOVE "BBBB" TO KB-REC
           WRITE KB-REC
           DISPLAY "K-W A=" ST-A " B=" ST-B
           CLOSE KA
           CLOSE KB
           MOVE 0 TO N
           OPEN INPUT KS
           PERFORM UNTIL 1 = 2
             READ KS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "K-R" N "=" KS-REC
           END-PERFORM
           CLOSE KS
           DISPLAY "K-COUNT=" N.

       EXCLUSIVE-CASE.
           OPEN OUTPUT NS
           MOVE "SEED" TO NS-REC
           WRITE NS-REC
           CLOSE NS
           OPEN EXTEND NA
           DISPLAY "N-EXT=" ST-A
           MOVE "CCCC" TO NA-REC
           WRITE NA-REC
           MOVE "DDDD" TO NA-REC
           WRITE NA-REC
           DISPLAY "N-W=" ST-A
           CLOSE NA
           MOVE 0 TO N
           OPEN INPUT NS
           PERFORM UNTIL 1 = 2
             READ NS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "N-R" N "=" NS-REC
           END-PERFORM
           CLOSE NS
           DISPLAY "N-COUNT=" N.

       RELATIVE-CASE.
           OPEN OUTPUT RS
           MOVE "SEED" TO RS-REC
           WRITE RS-REC
           CLOSE RS
           OPEN EXTEND RA
           OPEN EXTEND RB
           DISPLAY "R-EXT A=" ST-A " B=" ST-B
           MOVE "AAAA" TO RA-REC
           WRITE RA-REC
           MOVE "BBBB" TO RB-REC
           WRITE RB-REC
           DISPLAY "R-W A=" ST-A " B=" ST-B
           DISPLAY "R-KA=" RK-A " R-KB=" RK-B
           CLOSE RA
           CLOSE RB
           MOVE 0 TO N
           OPEN INPUT RS
           PERFORM UNTIL 1 = 2
             READ RS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "R-R" N "=" RK-S " " RS-REC
           END-PERFORM
           CLOSE RS
           DISPLAY "R-COUNT=" N.

       INDEXED-CASE.
           OPEN OUTPUT XS
           MOVE "K002" TO XS-KEY
           MOVE "V002" TO XS-VAL
           WRITE XS-REC
           CLOSE XS
           OPEN EXTEND XA
           OPEN EXTEND XB
           DISPLAY "X-EXT A=" ST-A " B=" ST-B
           MOVE "K006" TO XA-KEY
           MOVE "AAAA" TO XA-VAL
           WRITE XA-REC
           MOVE "K004" TO XB-KEY
           MOVE "BBBB" TO XB-VAL
           WRITE XB-REC
           DISPLAY "X-W A=" ST-A " B=" ST-B
           CLOSE XA
           CLOSE XB
           MOVE 0 TO N
           OPEN INPUT XS
           PERFORM UNTIL 1 = 2
             READ XS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "X-R" N "=" XS-REC
           END-PERFORM
           CLOSE XS
           DISPLAY "X-COUNT=" N.
END PROGRAM PB739E02.
*>--- test
*> id: pb739_shared_extend_write_2023
*> rules: [GR-14.9.51.4-12, GR-14.9.51.4-19, GR-14.9.51.4-31]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB739EXW.
      *> kb/Work PB739 - TWO file connectors extending ONE shared
      *> physical file, interleaved WRITE by WRITE, on every organization
      *> and framing that admits the extend mode.
      *>
      *> WHY THIS IS A DIFFERENT TEST FROM pb713_shared_extend_open.
      *> PB713 proved the shared OPEN EXTEND itself succeeds. This proves
      *> what the WRITEs through two such connectors then do, which was
      *> the half left GAP: both reported '00' and one of the two records
      *> was NOT IN THE FILE. GR-14.9.51.4-19 is the row.
      *>
      *> THE RULES.
      *> 14.9.51.4 GR19: "If two or more file connectors for a sequential
      *> file add records by sharing the physical file after opening it in
      *> extend mode, the added records follow the records present in the
      *> physical file when it was opened, but are otherwise in an
      *> undefined order." Both added records shall be in the file, after
      *> the pre-existing one. ONLY THEIR RELATIVE ORDER IS UNDEFINED.
      *> 14.9.51.4 GR12: "The successful execution of a WRITE statement
      *> releases a logical record to the operating environment." A '00'
      *> is a promise that the record is out, not buffered.
      *> 9.1.15 3): "The sharing with all other mode allows concurrent
      *> access to a physical file through other file connectors
      *> specifying input, I-O, or extend mode", and 14.9.27.4 Table 19
      *> makes ALL OTHER/EXTEND against ALL OTHER/EXTEND a Normal open -
      *> so the whole shape is one the standard admits.
      *>
      *> WHAT IS PINNED AND WHAT IS LATITUDE. The COUNT and the PRESENCE
      *> of both added records are the conformance requirement (GR19 +
      *> GR12). Their relative ORDER is GR19's "undefined order" and the
      *> order printed below is this compiler's determinate choice inside
      *> that latitude: GR12 releases each record at its own WRITE, so the
      *> records reach the file in the order the WRITE statements ran.
      *>
      *> RELATIVE. 14.9.51.4 GR29 a): "If the open mode is extend, the
      *> first record released after the OPEN is assigned a record number
      *> that is one greater than the highest relative record number
      *> existing in the physical file. Subsequent records released have
      *> relative record numbers that are ascending ordinal numbers. If
      *> the physical file is shared and the open mode is extend, the
      *> record numbers are not necessarily consecutive." GR31 says it
      *> from the other side: "the relative key values returned are
      *> ascending, but not necessarily consecutive." So A's release over
      *> a file holding RRN 1 is 0002, and B's - taken when the file holds
      *> RRN 2 - is 0003. The number is read from the file AT THE RELEASE.
      *>
      *> INDEXED. 14.9.51.4 GR38: the first record released in the extend
      *> mode "shall have a prime record key whose value is greater than
      *> the highest prime record key value existing in the physical file
      *> when it was opened THROUGH THAT FILE CONNECTOR". Per connector -
      *> so with both connectors opened over a file holding K002, A may
      *> release K006 and B may then release K004, which is lower than
      *> A's and still '00'. That asymmetry is the rule's own wording and
      *> is why the indexed leg writes its keys in DESCENDING order.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> LINE SEQUENTIAL is COBOL-2023 (12.4.5.10.3 GR2; kb/Work PB688),
      *> which is why the 2002 twin of this golden omits this leg.
           SELECT LS ASSIGN TO "pb739l.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT LA ASSIGN TO "pb739l.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT LB ASSIGN TO "pb739l.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
      *> record sequential, FIXED width - the framing whose append offset
      *> is pure arithmetic, and the one that hid the defect from every
      *> earlier probe
           SELECT FS ASSIGN TO "pb739f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT FA ASSIGN TO "pb739f.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT FB ASSIGN TO "pb739f.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
      *> record sequential, RECORD IS VARYING - each record carries its
      *> own length prefix, so a lost record loses a whole frame
           SELECT VS ASSIGN TO "pb739v.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT VA ASSIGN TO "pb739v.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT VB ASSIGN TO "pb739v.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
      *> LOCK MODE clause and NO SHARING clause in the file control entry.
      *> RE-DERIVED BY kb/Work PB322: a LOCK MODE clause is not a sharing
      *> specification (9.1.15), so without more these two connectors would
      *> hold SHARING WITH NO OTHER (OPEN EXTEND's implementor default) and
      *> the second OPEN would be refused '61'. The OPENs below carry the
      *> SHARING WITH ALL OTHER phrase (14.9.27.4 GR23: the phrase gives the
      *> sharing mode when the entry has none; 14.9.27.3 SR8 is satisfied by
      *> the entry's LOCK MODE clause), so the append discipline still
      *> keys on the posture of a connector whose entry wrote no SHARING.
           SELECT KS ASSIGN TO "pb739k.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT KA ASSIGN TO "pb739k.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT KB ASSIGN TO "pb739k.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
      *> SHARING WITH NO OTHER, ONE connector, TWO writes - the control.
      *> An exclusive extend keeps the plain append handle, and its two
      *> records shall still be consecutive and in order.
           SELECT NS ASSIGN TO "pb739n.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT NA ASSIGN TO "pb739n.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS ST-A.
           SELECT RS ASSIGN TO "pb739r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK-S
               FILE STATUS IS ST-S.
           SELECT RA ASSIGN TO "pb739r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK-A
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT RB ASSIGN TO "pb739r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK-B
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
           SELECT XS ASSIGN TO "pb739x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XS-KEY
               FILE STATUS IS ST-S.
           SELECT XA ASSIGN TO "pb739x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XA-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT XB ASSIGN TO "pb739x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XB-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
       DATA DIVISION.
       FILE SECTION.
       FD LS.
       01 LS-REC PIC X(4).
       FD LA.
       01 LA-REC PIC X(4).
       FD LB.
       01 LB-REC PIC X(4).
       FD FS.
       01 FS-REC PIC X(4).
       FD FA.
       01 FA-REC PIC X(4).
       FD FB.
       01 FB-REC PIC X(4).
       FD VS RECORD IS VARYING IN SIZE FROM 3 TO 8
              DEPENDING ON V-LEN.
       01 VS-REC PIC X(8).
       FD VA RECORD IS VARYING IN SIZE FROM 3 TO 8
              DEPENDING ON V-LEN.
       01 VA-REC PIC X(8).
       FD VB RECORD IS VARYING IN SIZE FROM 3 TO 8
              DEPENDING ON V-LEN.
       01 VB-REC PIC X(8).
       FD KS.
       01 KS-REC PIC X(4).
       FD KA.
       01 KA-REC PIC X(4).
       FD KB.
       01 KB-REC PIC X(4).
       FD NS.
       01 NS-REC PIC X(4).
       FD NA.
       01 NA-REC PIC X(4).
       FD RS.
       01 RS-REC PIC X(4).
       FD RA.
       01 RA-REC PIC X(4).
       FD RB.
       01 RB-REC PIC X(4).
       FD XS.
       01 XS-REC.
          05 XS-KEY PIC X(4).
          05 XS-VAL PIC X(4).
       FD XA.
       01 XA-REC.
          05 XA-KEY PIC X(4).
          05 XA-VAL PIC X(4).
       FD XB.
       01 XB-REC.
          05 XB-KEY PIC X(4).
          05 XB-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST-S PIC XX.
       01 ST-A PIC XX.
       01 ST-B PIC XX.
       01 RK-S PIC 9(4).
       01 RK-A PIC 9(4).
       01 RK-B PIC 9(4).
       01 V-LEN PIC 9(4).
       01 N     PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM LINE-CASE
           PERFORM FIXED-CASE
           PERFORM VARY-CASE
           PERFORM LOCKMODE-CASE
           PERFORM EXCLUSIVE-CASE
           PERFORM RELATIVE-CASE
           PERFORM INDEXED-CASE
           GOBACK.

       LINE-CASE.
           OPEN OUTPUT LS
           MOVE "SEED" TO LS-REC
           WRITE LS-REC
           CLOSE LS
           OPEN EXTEND LA
           OPEN EXTEND LB
           DISPLAY "L-EXT A=" ST-A " B=" ST-B
           MOVE "AAAA" TO LA-REC
           WRITE LA-REC
           MOVE "BBBB" TO LB-REC
           WRITE LB-REC
           DISPLAY "L-W A=" ST-A " B=" ST-B
           CLOSE LA
           CLOSE LB
           MOVE 0 TO N
           OPEN INPUT LS
           PERFORM UNTIL 1 = 2
             READ LS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "L-R" N "=" LS-REC
           END-PERFORM
           CLOSE LS
           DISPLAY "L-COUNT=" N.

       FIXED-CASE.
           OPEN OUTPUT FS
           MOVE "SEED" TO FS-REC
           WRITE FS-REC
           CLOSE FS
           OPEN EXTEND FA
           OPEN EXTEND FB
           DISPLAY "F-EXT A=" ST-A " B=" ST-B
           MOVE "AAAA" TO FA-REC
           WRITE FA-REC
           MOVE "BBBB" TO FB-REC
           WRITE FB-REC
           DISPLAY "F-W A=" ST-A " B=" ST-B
           CLOSE FA
           CLOSE FB
           MOVE 0 TO N
           OPEN INPUT FS
           PERFORM UNTIL 1 = 2
             READ FS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "F-R" N "=" FS-REC
           END-PERFORM
           CLOSE FS
           DISPLAY "F-COUNT=" N.

       VARY-CASE.
           OPEN OUTPUT VS
           MOVE "SEED" TO VS-REC
           MOVE 4 TO V-LEN
           WRITE VS-REC
           CLOSE VS
           OPEN EXTEND VA
           OPEN EXTEND VB
           DISPLAY "V-EXT A=" ST-A " B=" ST-B
           MOVE "AAAA" TO VA-REC
           MOVE 4 TO V-LEN
           WRITE VA-REC
           MOVE "BBBBB" TO VB-REC
           MOVE 5 TO V-LEN
           WRITE VB-REC
           DISPLAY "V-W A=" ST-A " B=" ST-B
           CLOSE VA
           CLOSE VB
           MOVE 0 TO N
           OPEN INPUT VS
           PERFORM UNTIL 1 = 2
             READ VS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "V-R" N "=" V-LEN " " VS-REC
           END-PERFORM
           CLOSE VS
           DISPLAY "V-COUNT=" N.

       LOCKMODE-CASE.
           OPEN OUTPUT KS
           MOVE "SEED" TO KS-REC
           WRITE KS-REC
           CLOSE KS
           OPEN EXTEND SHARING WITH ALL OTHER KA
           OPEN EXTEND SHARING WITH ALL OTHER KB
           DISPLAY "K-EXT A=" ST-A " B=" ST-B
           MOVE "AAAA" TO KA-REC
           WRITE KA-REC
           MOVE "BBBB" TO KB-REC
           WRITE KB-REC
           DISPLAY "K-W A=" ST-A " B=" ST-B
           CLOSE KA
           CLOSE KB
           MOVE 0 TO N
           OPEN INPUT KS
           PERFORM UNTIL 1 = 2
             READ KS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "K-R" N "=" KS-REC
           END-PERFORM
           CLOSE KS
           DISPLAY "K-COUNT=" N.

       EXCLUSIVE-CASE.
           OPEN OUTPUT NS
           MOVE "SEED" TO NS-REC
           WRITE NS-REC
           CLOSE NS
           OPEN EXTEND NA
           DISPLAY "N-EXT=" ST-A
           MOVE "CCCC" TO NA-REC
           WRITE NA-REC
           MOVE "DDDD" TO NA-REC
           WRITE NA-REC
           DISPLAY "N-W=" ST-A
           CLOSE NA
           MOVE 0 TO N
           OPEN INPUT NS
           PERFORM UNTIL 1 = 2
             READ NS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "N-R" N "=" NS-REC
           END-PERFORM
           CLOSE NS
           DISPLAY "N-COUNT=" N.

       RELATIVE-CASE.
           OPEN OUTPUT RS
           MOVE "SEED" TO RS-REC
           WRITE RS-REC
           CLOSE RS
           OPEN EXTEND RA
           OPEN EXTEND RB
           DISPLAY "R-EXT A=" ST-A " B=" ST-B
           MOVE "AAAA" TO RA-REC
           WRITE RA-REC
           MOVE "BBBB" TO RB-REC
           WRITE RB-REC
           DISPLAY "R-W A=" ST-A " B=" ST-B
           DISPLAY "R-KA=" RK-A " R-KB=" RK-B
           CLOSE RA
           CLOSE RB
           MOVE 0 TO N
           OPEN INPUT RS
           PERFORM UNTIL 1 = 2
             READ RS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "R-R" N "=" RK-S " " RS-REC
           END-PERFORM
           CLOSE RS
           DISPLAY "R-COUNT=" N.

       INDEXED-CASE.
           OPEN OUTPUT XS
           MOVE "K002" TO XS-KEY
           MOVE "V002" TO XS-VAL
           WRITE XS-REC
           CLOSE XS
           OPEN EXTEND XA
           OPEN EXTEND XB
           DISPLAY "X-EXT A=" ST-A " B=" ST-B
           MOVE "K006" TO XA-KEY
           MOVE "AAAA" TO XA-VAL
           WRITE XA-REC
           MOVE "K004" TO XB-KEY
           MOVE "BBBB" TO XB-VAL
           WRITE XB-REC
           DISPLAY "X-W A=" ST-A " B=" ST-B
           CLOSE XA
           CLOSE XB
           MOVE 0 TO N
           OPEN INPUT XS
           PERFORM UNTIL 1 = 2
             READ XS AT END EXIT PERFORM END-READ
             ADD 1 TO N
             DISPLAY "X-R" N "=" XS-REC
           END-PERFORM
           CLOSE XS
           DISPLAY "X-COUNT=" N.
END PROGRAM PB739EXW.
*>--- test
*> id: pb1587_write_released_keyed_organizations
*> rules: [GR-14.9.51.4-12, GR-9.1.15-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1587 - the RELATIVE and INDEXED twin of
      *> pb1587_write_released_to_input_reader: a record a WRITE released
      *> is in the physical file when the WRITE returns, so the INPUT
      *> connector that §2023:9.1.15 GR2 admits beside a SHARING WITH READ ONLY
      *> writer READs it, in EVERY organization.
      *>
      *> "The successful execution of a WRITE statement releases a
      *> logical record to the operating environment."
      *>   cite.py: OK  §2023:14.9.51.4 GR12  (General rules)
      *> "The sharing with read only mode restricts concurrent access
      *> to a physical file through file connectors other than this
      *> one, to input mode."
      *>   cite.py: OK  §2023:9.1.15 GR2  (Sharing mode)
      *> "If the record is not in the sequence above, the execution of
      *> the WRITE statement is unsuccessful, the invalid key condition
      *> exists, and the I-O status for the write file connector is set
      *> to '21'."
      *>   cite.py: OK  §2023:14.9.51.4 GR38  (General rules)
      *> "If the file position indicator indicates that an optional
      *> input file is not present or that no next or previous logical
      *> record exists, the I-O status value associated with file-name-1
      *> is set to '10', the at end condition exists"
      *>   cite.py: OK  §2023:14.9.30.4 GR21  (General rules)
      *>
      *> DERIVATION. RW and IW are the READ ONLY writers of a relative
      *> and an indexed file (sequential access), RR and IR their
      *> ALL OTHER readers (Table 19 admits an INPUT request of that mode
      *> beside a READ ONLY OUTPUT connector).
      *>   REL the file is empty: RR's READ is '10' (AT END phrase);
      *>     RW releases two records (relative record numbers 1 and 2 by
      *>     §2023:14.9.51.4 GR29a); a fresh RR reads both, then '10'.
      *>   IDX the file is empty: IR's READ is '10'; IW releases K001
      *>     and K002; a third WRITE of K002 is not in ascending
      *>     sequence (GR38): '21', handled by the INVALID KEY phrase,
      *>     and the fourth, K001, is the same refusal with NO phrase
      *>     (the FILE STATUS item carries it and the run goes on).
      *>     Neither refused record is released, so a fresh IR reads
      *>     exactly K001 and K002, then '10'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1587KEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RW ASSIGN TO "pb1587rel.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               SHARING WITH READ ONLY
               FILE STATUS IS RW-ST.
           SELECT RR ASSIGN TO "pb1587rel.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS RR-ST.
           SELECT IW ASSIGN TO "pb1587idx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IW-KEY
               SHARING WITH READ ONLY
               FILE STATUS IS IW-ST.
           SELECT IR ASSIGN TO "pb1587idx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IR-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS IR-ST.
       DATA DIVISION.
       FILE SECTION.
       FD RW.
       01 RW-REC PIC X(8).
       FD RR.
       01 RR-REC PIC X(8).
       FD IW.
       01 IW-REC.
          05 IW-KEY PIC X(4).
          05 IW-VAL PIC X(4).
       FD IR.
       01 IR-REC.
          05 IR-KEY PIC X(4).
          05 IR-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 RW-ST  PIC XX.
       01 RR-ST  PIC XX.
       01 IW-ST  PIC XX.
       01 IR-ST  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RW
           DISPLAY "REL OPEN RW " RW-ST
           OPEN INPUT RR
           DISPLAY "REL OPEN RR " RR-ST
           READ RR
               AT END DISPLAY "REL READ AT END " RR-ST
               NOT AT END DISPLAY "REL READ GOT " RR-REC
           END-READ
           CLOSE RR
           MOVE "REL-ONE " TO RW-REC
           WRITE RW-REC
           DISPLAY "REL WRITE " RW-ST
           MOVE "REL-TWO " TO RW-REC
           WRITE RW-REC
           DISPLAY "REL WRITE " RW-ST
           OPEN INPUT RR
           READ RR
           DISPLAY "REL READ " RR-ST " " RR-REC
           READ RR
           DISPLAY "REL READ " RR-ST " " RR-REC
           READ RR
               AT END DISPLAY "REL READ AT END " RR-ST
               NOT AT END DISPLAY "REL READ GOT " RR-REC
           END-READ
           CLOSE RR
           CLOSE RW
           OPEN OUTPUT IW
           DISPLAY "IDX OPEN IW " IW-ST
           OPEN INPUT IR
           DISPLAY "IDX OPEN IR " IR-ST
           READ IR
               AT END DISPLAY "IDX READ AT END " IR-ST
               NOT AT END DISPLAY "IDX READ GOT " IR-REC
           END-READ
           CLOSE IR
           MOVE "K001AAAA" TO IW-REC
           WRITE IW-REC
           DISPLAY "IDX WRITE " IW-ST
           MOVE "K002BBBB" TO IW-REC
           WRITE IW-REC
           DISPLAY "IDX WRITE " IW-ST
           MOVE "K002CCCC" TO IW-REC
           WRITE IW-REC
               INVALID KEY DISPLAY "IDX WRITE INVALID KEY " IW-ST
               NOT INVALID KEY DISPLAY "IDX WRITE ACCEPTED " IW-ST
           END-WRITE
           MOVE "K001DDDD" TO IW-REC
           WRITE IW-REC
           DISPLAY "IDX WRITE " IW-ST
           OPEN INPUT IR
           READ IR
           DISPLAY "IDX READ " IR-ST " " IR-REC
           READ IR
           DISPLAY "IDX READ " IR-ST " " IR-REC
           READ IR
               AT END DISPLAY "IDX READ AT END " IR-ST
               NOT AT END DISPLAY "IDX READ GOT " IR-REC
           END-READ
           CLOSE IR
           CLOSE IW
           GOBACK.
END PROGRAM PB1587KEY.
*>--- test
*> id: pb1587_write_released_line_sequential
*> rules: [GR-14.9.51.4-12, GR-9.1.15-2]
*> accept: [2023]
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
      *> READ ONLY OUTPUT or EXTEND connector). Each leg is one line
      *> sequential physical file (LINE SEQUENTIAL is a 2023 organization).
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
       PROGRAM-ID. PB1587LSQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT W ASSIGN TO "pb1587lsq.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               SHARING WITH READ ONLY
               FILE STATUS IS W-ST.
           SELECT R ASSIGN TO "pb1587lsq.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS R-ST.
           SELECT R2 ASSIGN TO "pb1587lsq.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               SHARING WITH READ ONLY
               FILE STATUS IS R2-ST.
           SELECT N ASSIGN TO "pb1587lsqn.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS N-ST.
           SELECT NR ASSIGN TO "pb1587lsqn.dat"
               ORGANIZATION IS LINE SEQUENTIAL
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
END PROGRAM PB1587LSQ.
