      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_start_no_record_locks
      *> rules: [GR-14.9.41.4-3]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.41.4 GR3 — "The execution of the START statement
      *> does not detect, acquire, or release record locks."
      *> Three prohibitions, one line of evidence each. Two file
      *> connectors, FA and FB, share one physical indexed file with
      *> SHARING WITH ALL OTHER and LOCK MODE IS AUTOMATIC, so
      *> §2023:12.4.5.9.4 GR4 applies — "If the AUTOMATIC phrase is
      *> specified, the lock mode is automatic. Records are locked when
      *> any READ statement is executed."
      *>   AREAD   FA reads BBB200 -> '00', and by GR4 now holds its
      *>           lock.
      *>   BLOCKED FB reads the same record -> '51' (§2023:9.1.13.8 GR1,
      *>           "an attempt to access a record that is currently
      *>           locked by another file connector"). This line makes
      *>           the three that follow meaningful: without it a
      *>           uniform '00' would prove nothing.
      *>   ASTART  FA issues a START. It succeeds, '00'.
      *>   STILL   ...does NOT RELEASE: FB's read of BBB200 is STILL
      *>           '51'. §2023:12.4.5.9.4 GR6 states the same exemption from
      *>           the other side — "Execution of any I-O statement
      *>           except START releases any previously locked record
      *>           in that file for that file connector" — so had this
      *>           been a READ instead, FB would now see '00'.
      *>   NOTHELD ...does NOT ACQUIRE: CCC300, the record FA's START
      *>           positioned at, is NOT locked, so FB reads it '00'.
      *>   BSTART  ...does NOT DETECT: FB starts on BBB200, the record
      *>           FA holds locked, and gets '00' — a START never
      *>           consults the lock, where FB's READ of the very same
      *>           record was refused.
      *> The three records are seeded through a third connector that is
      *> closed before FA and FB open, so Table 19 (§2023:14.9.27.4 GR4) has
      *> only the two sharing-with-all-other connectors to arbitrate,
      *> and both opens are "Normal open".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1STR03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "l1str03.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS S-KEY
               FILE STATUS IS ST-S.
           SELECT FA ASSIGN TO "l1str03.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS A-KEY
               FILE STATUS IS ST-A
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
           SELECT FB ASSIGN TO "l1str03.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS B-KEY
               FILE STATUS IS ST-B
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 S-REC.
          05 S-KEY PIC X(6).
          05 S-VAL PIC X(4).
       FD FA.
       01 A-REC.
          05 A-KEY PIC X(6).
          05 A-VAL PIC X(4).
       FD FB.
       01 B-REC.
          05 B-KEY PIC X(6).
          05 B-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST-S PIC XX.
       01 ST-A PIC XX.
       01 ST-B PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FS
           MOVE "AAA100" TO S-KEY
           MOVE "VAAA" TO S-VAL
           WRITE S-REC
           MOVE "BBB200" TO S-KEY
           MOVE "VBBB" TO S-VAL
           WRITE S-REC
           MOVE "CCC300" TO S-KEY
           MOVE "VCCC" TO S-VAL
           WRITE S-REC
           CLOSE FS
           OPEN I-O FA
           DISPLAY "OPENA=" ST-A
           OPEN I-O FB
           DISPLAY "OPENB=" ST-B
      *> FA locks BBB200 (LOCK MODE AUTOMATIC).
           MOVE "BBB200" TO A-KEY
           READ FA INVALID KEY CONTINUE END-READ
           DISPLAY "AREAD=" ST-A
           MOVE "BBB200" TO B-KEY
           READ FB INVALID KEY CONTINUE END-READ
           DISPLAY "BLOCKED=" ST-B
      *> The START under test.
           MOVE "BBB200" TO A-KEY
           START FA KEY IS > A-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "ASTART=" ST-A
      *> ...did not RELEASE FA's lock.
           MOVE "BBB200" TO B-KEY
           READ FB INVALID KEY CONTINUE END-READ
           DISPLAY "STILL=" ST-B
      *> ...did not ACQUIRE a lock on the record it positioned at.
           MOVE "CCC300" TO B-KEY
           READ FB INVALID KEY CONTINUE END-READ
           DISPLAY "NOTHELD=" ST-B
      *> ...does not DETECT a lock another connector holds.
           MOVE "BBB200" TO B-KEY
           START FB KEY IS EQUAL TO B-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "BSTART=" ST-B
           CLOSE FA
           CLOSE FB
           GOBACK.
       END PROGRAM L1STR03.
      *>--- test
      *> id: pb5076-start-without-invalid-key-85
      *> rules: [GR-14.9.41.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5076 - 1985:IX.4.7.3 SR3: "The INVALID KEY phrase must be specified if no applicable USE AFTER STANDARD EXCEPTION
      *>   procedure is specified for file-name-1." (cite.py: OK).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5076N6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB5076N6.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XREC.
           05  XK  PIC X(2).
           05  XD  PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT XF.
           MOVE "AA" TO XK.
           START XF KEY IS EQUAL TO XK.
           CLOSE XF.
           STOP RUN.
      *>--- test
      *> id: pb370_start_forward_operators
      *> rules: [GR-14.9.41.4-9]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.41.4 GR9a (RELATIVE FILES): "If the relational
      *> operator is EQUAL, GREATER, NOT LESS, or GREATER OR EQUAL, the
      *> file position indicator is set to the relative record number of
      *> the first logical record in the file whose key satisfies the
      *> comparison searching the file sequentially."
      *> The COMPLEMENT of start-reverse-operators-2002 (kb/Work PB370):
      *> that gate folds the written operator with the binder's own
      *> relational fold and refuses only the REVERSE results (< and <=)
      *> below 2002. NOT LESS and NOT < fold to >=, a FORWARD search,
      *> and are COBOL-85 (the NIST CCVS-85 programs write them), so at
      *> --std 85 they must still compile and search forward. A gate
      *> keyed on the word LESS, or on the presence of NOT, would refuse
      *> this program.
      *> FR holds relative record numbers 2, 4 and 6; READ NEXT after
      *> each START prints the selected record and its number in RK.
      *>   NL3  KEY NOT LESS 3: forward, the first number >= 3 is 4.
      *>   NS5  KEY NOT < 5: forward, 6.
      *>   GT2  KEY GREATER 2: forward, 4.
      *>   EQ6  KEY EQUAL 6: 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370SF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "pb370sf.dat"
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
       MAIN.
           OPEN OUTPUT FR
           MOVE 2 TO RK MOVE "REC-2" TO R-REC WRITE R-REC
               INVALID KEY CONTINUE END-WRITE
           MOVE 4 TO RK MOVE "REC-4" TO R-REC WRITE R-REC
               INVALID KEY CONTINUE END-WRITE
           MOVE 6 TO RK MOVE "REC-6" TO R-REC WRITE R-REC
               INVALID KEY CONTINUE END-WRITE
           CLOSE FR
           OPEN INPUT FR
           MOVE 3 TO RK
           START FR KEY IS NOT LESS THAN RK
               INVALID KEY DISPLAY "NL3 INVALID"
           END-START
           READ FR NEXT AT END DISPLAY "NL3 AT END" END-READ
           MOVE RK TO RK-E
           DISPLAY "NL3 " ST " " RK-E " " R-REC
           MOVE 5 TO RK
           START FR KEY IS NOT < RK
               INVALID KEY DISPLAY "NS5 INVALID"
           END-START
           READ FR NEXT AT END DISPLAY "NS5 AT END" END-READ
           MOVE RK TO RK-E
           DISPLAY "NS5 " ST " " RK-E " " R-REC
           MOVE 2 TO RK
           START FR KEY GREATER RK
               INVALID KEY DISPLAY "GT2 INVALID"
           END-START
           READ FR NEXT AT END DISPLAY "GT2 AT END" END-READ
           MOVE RK TO RK-E
           DISPLAY "GT2 " ST " " RK-E " " R-REC
           MOVE 6 TO RK
           START FR KEY EQUAL RK
               INVALID KEY DISPLAY "EQ6 INVALID"
           END-START
           READ FR NEXT AT END DISPLAY "EQ6 AT END" END-READ
           MOVE RK TO RK-E
           DISPLAY "EQ6 " ST " " RK-E " " R-REC
           CLOSE FR
           EXIT PROGRAM.
       END PROGRAM PB370SF.
      *>--- test
      *> id: pb370_start_relative_reverse
      *> rules: [GR-14.9.41.4-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.41.4 GR9 (RELATIVE FILES) - the START comparison is
      *> NUMERIC ("Numeric comparison rules apply") and its DIRECTION
      *> follows the relational operator:
      *>   a) "If the relational operator is EQUAL, GREATER, NOT LESS,
      *>      or GREATER OR EQUAL, the file position indicator is set
      *>      to the relative record number of the first logical record
      *>      in the file whose key satisfies the comparison searching
      *>      the file sequentially."
      *>   b) "If the relational operator is LESS, NOT GREATER, or LESS
      *>      OR EQUAL, the file position indicator is set to the
      *>      relative record number of the first logical record in the
      *>      file whose key satisfies the comparison searching the file
      *>      in reverse order."
      *>   c) "If the comparison is not satisfied by any record in the
      *>      file, the invalid key condition exists and the execution
      *>      of the START statement is unsuccessful."
      *> The reverse-search operators are a COBOL-2002 introduction
      *> (start-reverse-operators-2002; §2023:A.3 item 39 binds them to READ
      *> PREVIOUS), so this golden runs at 2002; the negative
      *> pb370-start-reverse-operator-85 pins the gate below it.
      *> FR holds records at relative record numbers 2, 4 and 6 only.
      *> Each START is followed by READ NEXT, which (§2023:14.9.30.4 GR21b
      *> and GR25) makes the selected record available and moves its
      *> number into RK, so the file position indicator prints outright.
      *>   LT5  KEY < 5: searching in REVERSE, the first record whose
      *>        number is < 5 is 4 - NOT 2, the lowest such number,
      *>        which is what a forward search would find. This is the
      *>        leg that tells b) from a).
      *>   NG5  KEY NOT GREATER 5: the same reverse search, 4.
      *>   LE4  KEY LESS OR EQUAL 4: reverse, and 4 itself satisfies <=.
      *>   GT4  KEY > 4: forward (a), the first number above 4 is 6.
      *>   NL5  KEY NOT LESS 5: forward, 6.
      *>   EQ3  KEY = 3: no record 3, so c): INVALID KEY and '23' (the
      *>        one §2023:9.1.13.5 invalid-key value a START can produce).
      *>   LT2  KEY < 2: no record numbered below 2 - c) again.
      *>   NUM  RK is COMP: KEY > RK with RK = 4 compares the NUMBER 4,
      *>        never a character image - 6 again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370SR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "pb370sr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
           SELECT FB ASSIGN TO "pb370sb.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS BK
               FILE STATUS IS SB.
       DATA DIVISION.
       FILE SECTION.
       FD FR.
       01 R-REC PIC X(5).
       FD FB.
       01 B-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 BK PIC 9(4) COMP.
       01 ST PIC XX.
       01 SB PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FR
           MOVE 2 TO RK MOVE "REC-2" TO R-REC WRITE R-REC
           MOVE 4 TO RK MOVE "REC-4" TO R-REC WRITE R-REC
           MOVE 6 TO RK MOVE "REC-6" TO R-REC WRITE R-REC
           CLOSE FR
           OPEN OUTPUT FB
           MOVE 2 TO BK MOVE "BIN-2" TO B-REC WRITE B-REC
           MOVE 4 TO BK MOVE "BIN-4" TO B-REC WRITE B-REC
           MOVE 6 TO BK MOVE "BIN-6" TO B-REC WRITE B-REC
           CLOSE FB
           OPEN INPUT FR
           MOVE 5 TO RK
           START FR KEY < RK
               INVALID KEY DISPLAY "LT5 INVALID"
           END-START
           READ FR NEXT AT END DISPLAY "LT5 AT END" END-READ
           DISPLAY "LT5 " ST " " RK " " R-REC
           MOVE 5 TO RK
           START FR KEY IS NOT GREATER THAN RK
               INVALID KEY DISPLAY "NG5 INVALID"
           END-START
           READ FR NEXT AT END DISPLAY "NG5 AT END" END-READ
           DISPLAY "NG5 " ST " " RK " " R-REC
           MOVE 4 TO RK
           START FR KEY IS LESS THAN OR EQUAL TO RK
               INVALID KEY DISPLAY "LE4 INVALID"
           END-START
           READ FR NEXT AT END DISPLAY "LE4 AT END" END-READ
           DISPLAY "LE4 " ST " " RK " " R-REC
           MOVE 4 TO RK
           START FR KEY > RK
               INVALID KEY DISPLAY "GT4 INVALID"
           END-START
           READ FR NEXT AT END DISPLAY "GT4 AT END" END-READ
           DISPLAY "GT4 " ST " " RK " " R-REC
           MOVE 5 TO RK
           START FR KEY IS NOT LESS THAN RK
               INVALID KEY DISPLAY "NL5 INVALID"
           END-START
           READ FR NEXT AT END DISPLAY "NL5 AT END" END-READ
           DISPLAY "NL5 " ST " " RK " " R-REC
           MOVE 3 TO RK
           START FR KEY = RK
               INVALID KEY DISPLAY "EQ3 INVALID"
               NOT INVALID KEY DISPLAY "EQ3 FOUND"
           END-START
           DISPLAY "EQ3 " ST
           MOVE 2 TO RK
           START FR KEY < RK
               INVALID KEY DISPLAY "LT2 INVALID"
               NOT INVALID KEY DISPLAY "LT2 FOUND"
           END-START
           DISPLAY "LT2 " ST
           CLOSE FR
           OPEN INPUT FB
           MOVE 4 TO BK
           START FB KEY > BK
               INVALID KEY DISPLAY "NUM INVALID"
           END-START
           READ FB NEXT AT END DISPLAY "NUM AT END" END-READ
           DISPLAY "NUM " SB " " BK " " B-REC
           CLOSE FB
           GOBACK.
       END PROGRAM PB370SR.
      *>--- test
      *> id: pb370-start-reverse-operator-85
      *> rules: [GR-14.9.41.4-9, GR-14.9.41.4-17]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.41.4 GR9b / GR17 d): LESS, NOT GREATER and LESS OR
      *> EQUAL in the START KEY phrase select a REVERSE search; §2023:A.3
      *> item 39 binds them to READ ... PREVIOUS as one reverse-access
      *> capability, a COBOL-2002 introduction
      *> (start-reverse-operators-2002, kb/Work PB370). COBOL-85's START
      *> searches forward only, so at --std 85 each reverse spelling
      *> draws COBOL0900. The constructs.json row's own source writes
      *> LESS THAN; this case writes the two spellings whose fold is not
      *> visible in their first word: NOT GREATER (a NOT that turns a
      *> forward word into a reverse operator) and the symbol <=. The
      *> forward spellings (NOT LESS, NOT <) stay legal at 85:
      *> conformance:cases/14.9.41-START/pb370_start_forward_operators.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370NR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "pb370nr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD FR.
       01 R-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT FR
           MOVE 5 TO RK
           START FR KEY IS NOT GREATER THAN RK
               INVALID KEY DISPLAY "NG INVALID"
           END-START
           START FR KEY <= RK
               INVALID KEY DISPLAY "LE INVALID"
           END-START
           CLOSE FR
           STOP RUN.
      *>--- test
      *> id: pb352_start_sequential_first_last_line
      *> rules: [SR-14.9.41.3-2]
      *> accept: [2023]
      *> portable: unverified
      *> constructs: [start-first-last-2002]
      *>---
      *> ISO 1989:2023 §2023:14.9.41 START FIRST/LAST on the LINE SEQUENTIAL
      *> type of the sequential organization — the half of
      *> 2002/pb352_start_sequential_first_last (kb/Work PB352) that
      *> cannot live below 2023, because ORGANIZATION IS LINE
      *> SEQUENTIAL is a COBOL-2023 introduction (§2023:12.4.5.10.3 GR2; the
      *> Foreword's list of the main changes over ISO/IEC 1989:2014 —
      *> kb/Work PB688). The 2002 program keeps the record-sequential
      *> legs, so START FIRST/LAST is still pinned at the OLDEST
      *> edition that has it; this one pins that GR20/GR21 are stated
      *> over "records" and NOT over a framing.
      *> The values below are read off the general rules, not off a run:
      *>   §2023:12.4.5.10.3 GR2 "The LINE SEQUENTIAL phrase specifies that
      *>         the file organization is line sequential", and
      *>         §2023:9.1.7.2 makes line sequential one of the two types of
      *>         SEQUENTIAL file — so §2023:14.9.41.3 SR2 ("If the
      *>         organization of the file referenced by file-name-1 is
      *>         sequential, either the FIRST or the LAST phrase shall
      *>         be specified") governs this file exactly as it governs
      *>         a record-sequential one.
      *>   GR21  LAST — the file position indicator is set to "the
      *>         record number of the last existing logical record in
      *>         the physical file"; three records exist, so the START
      *>         succeeds ('00', §2023:9.1.13.2 GR1) and NOT INVALID KEY
      *>         runs (§2023:9.1.14).
      *>   §2023:14.9.30.4 GR21b — "If the file position indicator was
      *>         established by a prior successful OPEN or START
      *>         statement, the first existing record that is selected
      *>         is made available": INCLUSIVE positioning, so the READ
      *>         after START LAST delivers the LAST record, L-3.
      *>   GR20  FIRST — the twin at record 1, so the READ after START
      *>         FIRST delivers L-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P352SQFLN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LSF ASSIGN TO "p352sqln.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS ST-L.
       DATA DIVISION.
       FILE SECTION.
       FD LSF.
       01 LS-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 ST-L PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT LSF
           MOVE "L-1" TO LS-REC
           WRITE LS-REC
           MOVE "L-2" TO LS-REC
           WRITE LS-REC
           MOVE "L-3" TO LS-REC
           WRITE LS-REC
           CLOSE LSF
           OPEN INPUT LSF
           START LSF LAST
               INVALID KEY DISPLAY "LL-INV"
               NOT INVALID KEY DISPLAY "LL-OK"
           END-START
           DISPLAY "LSL=" ST-L
           READ LSF AT END CONTINUE END-READ
           DISPLAY "LR1=" LS-REC
           START LSF FIRST
               INVALID KEY DISPLAY "LF-INV"
               NOT INVALID KEY DISPLAY "LF-OK"
           END-START
           DISPLAY "LSF=" ST-L
           READ LSF AT END CONTINUE END-READ
           DISPLAY "LR2=" LS-REC
           CLOSE LSF
           GOBACK.
       END PROGRAM P352SQFLN.
      *>--- test
      *> id: pb602_start_key_identity
      *> rules: [SR-14.9.41.3-5, 1985-SR-VIII.4.7.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB602 - "SHALL BE THE DATA ITEM" IS AN IDENTITY OVER DATA ITEMS. This is the POSITIVE control
      *> for it: every form below IS the item its rule names, or is a reference whose identity the standard makes
      *> its own, and all of them must keep working. The refusals are
      *> conformance-suite/cases/14.9.41-START/pb602-start-key-refmod-slice.cob and pb602-start-key-renames-alias.cob.
      *>
      *> ISO 14.9.41.3 SR5 - "For relative files, data-name-1, if specified, shall be the data item specified in
      *>   the RELATIVE KEY clause in the associated file control entry."
      *> ISO 14.9.41.3 SR6 - the indexed operand is a) a prime or alternate record key of the file, or b) a
      *>   generic key within a record of the file.
      *> ISO 13.18.45.4 GR1 - "When the THROUGH phrase is not specified, all of the data attributes of
      *>   data-name-2 become the data attributes of data-name-1 and the storage area occupied by data-name-2
      *>   becomes the storage area occupied by data-name-1." Attributes AND storage are shared; the NAME is not,
      *>   and L4/L5 below are what pins the sharing after the identity was split out of it.
      *> ISO 13.18.45.4 GR2 - the THROUGH form "defines an alphanumeric group item that includes all elementary
      *>   items starting with data-name-2 ... and concluding with data-name-3".
      *>
      *> EDITION: --std 85. START, RELATIVE and INDEXED organizations and the RENAMES clause are all COBOL-85
      *> constructs and Annex E lists no change to 14.9.41 or 13.18.45, so the oldest edition is where a
      *> mis-gated screen would show first.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC:
      *>
      *> L1INV=NO / L1V=R1   SR5 is satisfied by the RELATIVE KEY item itself, so the START succeeds
      *>                     (14.9.41.4 GR17) and the following READ delivers relative record 1.
      *> L2INV=NO / L2V=K1   SR6 a) is satisfied by the prime record key itself.
      *> L3=WXYZ             GR2 - the THROUGH alias is an alphanumeric group item spanning WS-G1 and WS-G2, so
      *>                     a four-character move fills both.
      *> L4=   7             GR1 - the non-THROUGH alias has WS-RK's attributes (PIC 9(4)) and WS-RK's storage,
      *>                     so MOVE 7 TO RK-ALIAS makes WS-RK 0007. Splitting the IDENTITY question out of the
      *>                     place must not disturb either.
      *> L5=  10             GR1 again, as a RECEIVING arithmetic operand: ADD 3 TO RK-ALIAS is arithmetic on
      *>                     WS-RK's own numeric description.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB602KEYID85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb602rl.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-RK.
           SELECT IXF ASSIGN TO "pb602ix.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RL-REC PIC X(2).
       FD IXF.
       01 IX-REC.
          05 IX-KEY PIC X(4).
          05 IX-VAL PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-KEYS.
          05 WS-RK  PIC 9(4).
          05 WS-G1  PIC X(2).
          05 WS-G2  PIC X(2).
       66 RK-ALIAS RENAMES WS-RK.
       66 G-ALIAS RENAMES WS-G1 THROUGH WS-G2.
       01  WS-RK-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RLF
           MOVE 1 TO WS-RK
           MOVE "R1" TO RL-REC
           WRITE RL-REC INVALID KEY DISPLAY "WR1=BAD" END-WRITE
           CLOSE RLF
           OPEN OUTPUT IXF
           MOVE "K001" TO IX-KEY
           MOVE "K1" TO IX-VAL
           WRITE IX-REC INVALID KEY DISPLAY "WK1=BAD" END-WRITE
           CLOSE IXF

      *> ---- L1: SR5 satisfied by the RELATIVE KEY item itself
           OPEN INPUT RLF
           MOVE 1 TO WS-RK
           START RLF KEY IS = WS-RK
               INVALID KEY DISPLAY "L1INV=YES"
               NOT INVALID KEY DISPLAY "L1INV=NO"
           END-START
           READ RLF NEXT AT END CONTINUE END-READ
           DISPLAY "L1V=" RL-REC
           CLOSE RLF

      *> ---- L2: SR6 a) satisfied by the prime record key itself
           OPEN INPUT IXF
           MOVE "K001" TO IX-KEY
           START IXF KEY IS = IX-KEY
               INVALID KEY DISPLAY "L2INV=YES"
               NOT INVALID KEY DISPLAY "L2INV=NO"
           END-START
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "L2V=" IX-VAL
           CLOSE IXF

      *> ---- L3/L4/L5: the two RENAMES forms keep their attributes and their storage
           MOVE "WXYZ" TO G-ALIAS
           DISPLAY "L3=" WS-G1 WS-G2
           MOVE 7 TO RK-ALIAS
           MOVE WS-RK TO WS-RK-E
           DISPLAY "L4=" WS-RK-E
           ADD 3 TO RK-ALIAS
           MOVE WS-RK TO WS-RK-E
           DISPLAY "L5=" WS-RK-E
           EXIT PROGRAM.
       END PROGRAM PB602KEYID85.
      *>--- test
      *> id: pb354-start-operand-class-mismatch
      *> rules: [SR-14.9.41.3-6]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 14.9.41.3 SR6 b) 2. - "It has the same class, category, and usage as that record
      *> key." IX-NUM is class numeric, category numeric, usage packed-decimal; IX-KEY is class
      *> alphanumeric, category alphanumeric, usage display. The condition was omitted by an explicit
      *> design note ("a pre-existing looseness kept as-is"), and its absence also made SR6 b) 3.'s length
      *> test unsound: it compared a packed item's 4 character positions against an alphanumeric key's
      *> byte width, two incommensurable bases. Both halves of the rule land together.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P354CLSM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "p354clsm.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(6).
          05 IX-DATA PIC X(10).
       01 IX-REC3.
          05 IX-NUM   PIC 9(4) COMP-3.
          05 IX-NTAIL PIC X(13).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1234 TO IX-NUM
           START IXF KEY IS = IX-NUM END-START
           STOP RUN.
      *>--- test
      *> id: pb354-start-operand-outside-record
      *> rules: [SR-14.9.41.3-6]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 14.9.41.3 SR6 b) 1. - the operand's leftmost character position shall correspond to
      *> a record key's leftmost position "WITHIN A RECORD OF THE FILE". Nothing required that: the offset
      *> walk measured every operand inside its OWN topmost 01, so offset 0 in ANY 01 anywhere - a
      *> WORKING-STORAGE group included - collided with offset 0 in the record and bound as a generic key.
      *> WS-PART is not in a record of IXF and shall be rejected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P354WSOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "p354wsop.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(6).
          05 IX-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-OUTSIDE.
          05 WS-PART   PIC X(4).
          05 WS-FILLER PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           START IXF KEY IS = WS-PART END-START
           STOP RUN.
      *>--- test
      *> id: pb354-start-operand-too-long
      *> rules: [SR-14.9.41.3-6]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 14.9.41.3 SR6 b) 3. - "Its length is not greater than the length of that record key."
      *> IX-LONG begins at the prime key's leftmost character position within a record of the file and has the
      *> same class, category and usage, so b) 1. and b) 2. are both satisfied and b) 3. is the ONLY condition
      *> left to reject it: nine character positions against a six-character key. Its accept side is
      *> conformance:cases/12.4.5.12-RECORD-KEY/pb354_start_generic_key_ok K3 (a 3-character generic key over the same X(6) key), so
      *> the threshold is pinned from both directions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P354LONG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "p354long.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(6).
          05 IX-DATA PIC X(10).
       01 IX-REC2.
          05 IX-LONG PIC X(9).
          05 IX-LTL  PIC X(7).
       PROCEDURE DIVISION.
       MAIN.
           START IXF KEY IS = IX-LONG END-START
           STOP RUN.
      *>--- test
      *> id: pb5794-start-key-numeric-twin
      *> rules: [SR-14.9.41.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5794 - ISO 14.9.41.3 SR6 b) 2. requires the same class, category and usage as the record key.
      *> IX-NUM (PIC 9(4), class numeric) is the same width as the record key IX-KEY (PIC X(4), class
      *> alphanumeric) and begins at its character position, in a second record description of the file. The
      *> implicit key of GR4 is an item of the key's own class, category and usage, so a numeric item is no key:
      *> the positional match once compared offset and width alone and accepted it. The leg fails if it compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5794S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb5794s.dat"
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
           START IXF KEY IS NOT LESS THAN IX-NUM
               INVALID KEY DISPLAY "INVALID"
           END-START
           CLOSE IXF
           STOP RUN.
      *>--- test
      *> id: pb850-start-operand-alphanumeric-edited
      *> rules: [SR-14.9.41.3-6]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 14.9.41.3 SR6 b) 2. - "It has the same class, category, and usage as that record
      *> key." IX-ED (PIC XXBXX) begins at the key's leftmost character position and is no longer than it,
      *> and it is class alphanumeric and usage display like IX-KEY (PIC X(6)), but its category is
      *> ALPHANUMERIC-EDITED (8.5.2.4), not alphanumeric: 8.5.2.1 Table 2 lists the two separately. The
      *> comparison read the model's category alone, which carries both as PicCategory.Alphanumeric, and
      *> accepted the operand (kb/Work PB850's sibling sweep).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB850STAE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb850stae.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(6).
          05 IX-DATA PIC X(10).
       01 IX-REC2.
          05 IX-ED   PIC XXBXX.
          05 IX-TAIL PIC X(11).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IXF
           MOVE "ABCD" TO IX-ED
           START IXF KEY IS = IX-ED END-START
           CLOSE IXF
           STOP RUN.
