      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6771-external-relative-key-redefines
      *> rules: [GR-12.4.5.3-1]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6771. §2023:14.8.4.2 (the relative key items "shall refer to the same corresponding storage") with §2023:13.18.22.4 GR1: RRN is positions 1-4 of RD-K, the complete external record EXT-K described again by a REDEFINES, so
      *> the two keys are one external data item (the same record, the same characters) whatever each program calls it, and the
      *> program is accepted. PB6771R3A writes records 2 and 3; PB6771R3B moves 2 to its key and reads record 2, printing
      *> B[SECOND-REC] KEY[   2]. The leg fails if the name or the REDEFINES makes the keys two items (COBOL1575) or the read differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6771R3A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6771r3.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  REL-KEY PIC 9(4).
           05  FILLER  PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-REL.
           MOVE 2 TO REL-KEY.
           MOVE "SECOND-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW2".
           MOVE 3 TO REL-KEY.
           MOVE "THIRD-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW3".
           CLOSE EXT-REL.
           CALL "PB6771R3B".
           GOBACK.
       END PROGRAM PB6771R3A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6771R3B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6771r3.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RRN.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  FILLER  PIC X(8).
       01  RD-K REDEFINES EXT-K.
           05  RRN PIC 9(4).
           05  FILLER  PIC X(4).
       01  KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT EXT-REL.
           MOVE 2 TO RRN.
           READ EXT-REL INVALID KEY
           DISPLAY "NOREC".
           MOVE RRN TO KEY-E
           DISPLAY "B[" EXT-REC "] KEY[" KEY-E "]".
           CLOSE EXT-REL.
           EXIT PROGRAM.
       END PROGRAM PB6771R3B.
      *>--- test
      *> id: l1c11_key_native_collating_default
      *> rules: [GR-12.4.5.3-6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO §2023:12.4.5.3 GR6a — no COLLATING SEQUENCE clause: record
      *>   keys (prime and alternate) use the native alphanumeric order
      *> Rule: "If no COLLATING SEQUENCE clause is specified: a) the
      *>   collating sequence for alphanumeric record keys, both
      *>   primary and alternate, is the native alphanumeric collating
      *>   sequence"
      *>   cite.py --check 12.4.5.3 "the collating sequence for
      *>   alphanumeric record keys, both primary and alternate, is
      *>   the native alphanumeric collating sequence"
      *>   -> OK  §2023:12.4.5.3 GR6a  (General rules)
      *>   cite.py --check 9.1.8.2 "the order of sequential access when
      *>   NEXT is specified or implied on a READ statement is
      *>   ascending based on the value of the key of reference
      *>   according to the collating sequence of the physical file"
      *>   -> OK  §2023:9.1.8.2   (Sequential access mode)
      *> The PROGRAM COLLATING SEQUENCE AL-R puts "a" then "Z" before
      *> every other character:
      *>   cite.py --check 12.3.7.4 "Any characters of the native
      *>   collating sequence that are not specified in the literal
      *>   phrase shall assume a position in the collating sequence
      *>   that is greater than that of the highest character
      *>   specified in this literal phrase"
      *>   -> OK  §2023:12.3.7.4 GR7 2.  (General rules)
      *>   cite.py --check 12.3.6.4 "the initial alphanumeric program
      *>   collating sequence is the collating sequence associated with
      *>   alphabet-name-1" -> OK  §2023:12.3.6.4 GR9  (General rules)
      *> It governs comparisons but is NOT a COLLATING SEQUENCE clause
      *> of the file control entry, so GR6 a) still gives the keys the
      *> native order: UTF-16 code-unit order (docs/CONFORMANCE.md
      *> DOC-A.1-8), where "1" < "B" < "Z" < "a".
      *> Records (prime, alternate), written in this order:
      *>   (ZZ, Z1) (aa, 11) (BB, a1) (11, B1)
      *> Derivation:
      *>   PCS aa<11=Y   the relation uses AL-R ("a" ranks first), so
      *>                 the program sequence really is in effect. Its
      *>                 subject is the item W-AA holding "aa": a relation
      *>                 condition must reference a variable
      *>                 (§1985:VI.6.3.1.1 p3; kb/Work PB6844).
      *>   PRIME 11 BB ZZ aa  READ NEXT from OPEN by the prime key in
      *>                 native order ("1"<"B"<"Z"<"a"); under AL-R it
      *>                 would be aa ZZ 11 BB.
      *>   ALT aa 11 ZZ BB    START on the alternate key >= SPACES, then
      *>                 READ NEXT: alternate values 11 < B1 < Z1 < a1
      *>                 natively give primes aa 11 ZZ BB (under AL-R:
      *>                 a1 Z1 11 B1 -> BB ZZ aa 11).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX
           PROGRAM COLLATING SEQUENCE IS AL-R.
       SPECIAL-NAMES.
           ALPHABET AL-R IS "a" "Z".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-IX ASSIGN TO "L1C11E.IDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT
               FILE STATUS IS IX-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-IX.
       01 IX-REC.
          05 IX-KEY PIC XX.
          05 IX-ALT PIC XX.
       WORKING-STORAGE SECTION.
       01 IX-ST  PIC XX.
       01 W-LINE PIC X(20).
       01 W-PTR  PIC 99.
       01 W-EOF  PIC X.
       01 W-AA   PIC XX VALUE "aa".
       PROCEDURE DIVISION.
       MAIN-P.
           IF W-AA < "11"
               DISPLAY "PCS aa<11=Y"
           ELSE
               DISPLAY "PCS aa<11=N"
           END-IF.
           OPEN OUTPUT F-IX.
           MOVE "ZZZ1" TO IX-REC. WRITE IX-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "aa11" TO IX-REC. WRITE IX-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "BBa1" TO IX-REC. WRITE IX-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "11B1" TO IX-REC. WRITE IX-REC
               INVALID KEY CONTINUE END-WRITE
           .
           CLOSE F-IX.
           OPEN INPUT F-IX.
           MOVE "PRIME" TO W-LINE.
           MOVE 6 TO W-PTR.
           PERFORM WALK.
           DISPLAY W-LINE.
           MOVE SPACES TO IX-ALT.
           START F-IX KEY IS NOT LESS THAN IX-ALT
               INVALID KEY DISPLAY "START-FAILED " IX-ST
           END-START.
           MOVE "ALT" TO W-LINE.
           MOVE 4 TO W-PTR.
           PERFORM WALK.
           DISPLAY W-LINE.
           CLOSE F-IX.
           EXIT PROGRAM.
       WALK.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               READ F-IX NEXT RECORD
                   AT END MOVE "Y" TO W-EOF
                   NOT AT END
                       STRING " " IX-KEY DELIMITED BY SIZE
                           INTO W-LINE WITH POINTER W-PTR
                       END-STRING
               END-READ
           END-PERFORM.
       END PROGRAM L1C11E.
      *>--- test
      *> id: l1c11_key_native_national_default
      *> rules: [GR-12.4.5.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.4.5.3 GR6b — no COLLATING SEQUENCE: national keys
      *>   (prime and alternate) use the native national order
      *> Rule: "If no COLLATING SEQUENCE clause is specified: ... b) the
      *>   collating sequence for national record keys, both primary
      *>   and alternate, is the native national collating sequence."
      *>   cite.py --check 12.4.5.3 "the collating sequence for national
      *>   record keys, both primary and alternate, is the native
      *>   national collating sequence"
      *>   -> OK  §2023:12.4.5.3 GR6b  (General rules)
      *>   cite.py --check 9.1.8.2 "the order of sequential access when
      *>   NEXT is specified or implied on a READ statement is
      *>   ascending based on the value of the key of reference
      *>   according to the collating sequence of the physical file"
      *>   -> OK  §2023:9.1.8.2   (Sequential access mode)
      *> Native national order is UTF-16 code-unit order
      *> (docs/CONFORMANCE.md DOC-A.1-8): "B" (U+0042) < "a" (U+0061)
      *> < "f" (U+0066) < "é" (U+00E9). A locale or case-folding order
      *> would instead put a < B and é < f.
      *> Records (prime, alternate), written in this order:
      *>   (é1, a2) (f1, é2) (a1, B2) (B1, f2)
      *> Derivation (one line per record read, "<walk> <prime key>"):
      *>   PRIME B1, a1, f1, é1  READ NEXT from OPEN by the prime key.
      *>   ALT a1, é1, B1, f1    START on the alternate key >= SPACES,
      *>                         then READ NEXT: alternate values
      *>                         B2 < a2 < f2 < é2 give those primes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-IX ASSIGN TO "L1C11F.IDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT
               FILE STATUS IS IX-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-IX.
       01 IX-REC.
          05 IX-KEY PIC N(2).
          05 IX-ALT PIC N(2).
       WORKING-STORAGE SECTION.
       01 IX-ST  PIC XX.
       01 W-TAG  PIC X(5).
       01 W-EOF  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-IX.
           MOVE N"é1" TO IX-KEY. MOVE N"a2" TO IX-ALT.
           WRITE IX-REC.
           MOVE N"f1" TO IX-KEY. MOVE N"é2" TO IX-ALT.
           WRITE IX-REC.
           MOVE N"a1" TO IX-KEY. MOVE N"B2" TO IX-ALT.
           WRITE IX-REC.
           MOVE N"B1" TO IX-KEY. MOVE N"f2" TO IX-ALT.
           WRITE IX-REC.
           CLOSE F-IX.
           OPEN INPUT F-IX.
           MOVE "PRIME" TO W-TAG.
           PERFORM WALK.
           MOVE SPACES TO IX-ALT.
           START F-IX KEY IS NOT LESS THAN IX-ALT
               INVALID KEY DISPLAY "START-FAILED " IX-ST
           END-START.
           MOVE "ALT" TO W-TAG.
           PERFORM WALK.
           CLOSE F-IX.
           GOBACK.
       WALK.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               READ F-IX NEXT RECORD
                   AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY W-TAG " " IX-KEY
               END-READ
           END-PERFORM.
       END PROGRAM L1C11F.
      *>--- test
      *> id: l1c12_access_mode_sequential_default
      *> rules: [GR-12.4.5.5.3-1, GR-12.4.5.5.3-2, FMT-12.4.5.5.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.4.5.5.3 GR1/GR2 — no ACCESS MODE clause assumes
      *>   sequential; sequential access order
      *> GR1: "If the ACCESS MODE clause is not specified, sequential
      *>   access is assumed."
      *>   cite.py --check 12.4.5.5.3 "If the ACCESS MODE clause is not
      *>     specified, sequential access is
      *>     assumed."  -> OK  §2023:12.4.5.5.3 GR1  (General rules)
      *> GR2 a): "For sequential files this sequence is specified by
      *>   predecessor-successor record
      *> relationships established by the execution of WRITE statements
      *>   when the physical file is created
      *> or extended."
      *>   cite.py -> OK  §2023:12.4.5.5.3 GR2a  (General rules)
      *> GR2 b): "For relative files this sequence is the order of
      *>   ascending relative record numbers of
      *> existing records in the physical file."
      *>   cite.py -> OK  §2023:12.4.5.5.3 GR2b  (General rules)
      *> GR2 c): "For indexed files this sequence is ascending within a
      *>   given key of reference according to
      *> the collating sequence for that key."
      *>   cite.py -> OK  §2023:12.4.5.5.3 GR2c  (General rules)
      *> §2023:14.9.51.4 GR42a (WRITE, indexed): "When the write file
      *>   connector is open for output or extend in
      *> the sequential access mode and the value of the prime record
      *>   key is not greater than the value of
      *> the prime record key of the last record written through that
      *>   file connector, the I-O status
      *> associated with the write file connector is set to '21'."
      *>   cite.py -> OK  §2023:14.9.51.4 GR42  (General rules)
      *> §2023:14.9.30.4 GR25 (READ): "For a relative file, if the RELATIVE
      *>   KEY clause is specified for
      *> file-name-1, the execution of a READ statement moves the
      *>   relative record number of the record made
      *> available to the relative key data item"  -> cite.py OK
      *>   §2023:14.9.30.4 GR25
      *> SQ, RL, IX and IY have NO ACCESS MODE clause.  RLW and IXW
      *>   (ACCESS RANDOM / DYNAMIC) only BUILD
      *> the relative and indexed files out of order, so that sequential
      *>   reading must reorder them.
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   SQ: OUTPUT writes S2,S1; EXTEND writes S0; READ in WRITE
      *>     order (GR2 a)   => SQ:S2 / SQ:S1 / SQ:S0
      *>   RL: records at RRN 5,2,9 (written in that order).  RK is set
      *>     to 9 BEFORE the first READ: under
      *>       random access that would select R9; under the assumed
      *>         sequential access (GR1) READ returns
      *>       ascending RRN (GR2 b) and moves each RRN into RK (READ
      *>         GR25)       => RL:R2 02 / RL:R5 05 /
      *>       RL:R9 09, then AT END
      *>         => RL:END
      *>   IX: records C1,A3,B2 (prime key letter, alternate key digit).
      *>     Plain READ on the prime key,
      *>       ascending (GR2 c)
      *>         => IX:A3 / IX:B2 / IX:C1
      *>       START on the alternate key IX-ALT >= LOW-VALUE makes it
      *>         the key of reference; READ ascending on
      *>       it (GR2 c)
      *>         => IX:C1 / IX:B2 / IX:A3
      *>   IY: no ACCESS clause -> sequential (GR1), so WRITE C3 then A1
      *>     (key not greater) -> 00 then 21
      *>       (WRITE GR42 a); random/dynamic access would have accepted
      *>         A1       => IY:00 21
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C12J.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "L1C12J.SQ"
               FILE STATUS IS SQ-ST.
           SELECT RLW ASSIGN TO "L1C12J.RL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKW.
           SELECT RL ASSIGN TO "L1C12J.RL"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK
               FILE STATUS IS RL-ST.
           SELECT IXW ASSIGN TO "L1C12J.IX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IXW-KEY
               ALTERNATE RECORD KEY IS IXW-ALT.
           SELECT IX ASSIGN TO "L1C12J.IX"
               ORGANIZATION IS INDEXED
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT
               FILE STATUS IS IX-ST.
           SELECT IY ASSIGN TO "L1C12J.IY"
               ORGANIZATION IS INDEXED
               RECORD KEY IS IY-KEY
               FILE STATUS IS IY-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ.
       01  SQ-REC      PIC X(2).
       FD  RLW.
       01  RLW-REC     PIC X(2).
       FD  RL.
       01  RL-REC      PIC X(2).
       FD  IXW.
       01  IXW-REC.
           02  IXW-KEY PIC X.
           02  IXW-ALT PIC X.
       FD  IX.
       01  IX-REC.
           02  IX-KEY  PIC X.
           02  IX-ALT  PIC X.
       FD  IY.
       01  IY-REC.
           02  IY-KEY  PIC X.
           02  IY-VAL  PIC 9.
       WORKING-STORAGE SECTION.
       01  SQ-ST       PIC XX.
       01  RL-ST       PIC XX.
       01  IX-ST       PIC XX.
       01  IY-ST       PIC XX.
       01  IY-ST1      PIC XX.
       01  RKW         PIC 99.
       01  RK          PIC 99.
       01  WS-EOF      PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
      *> GR2 a) — sequential file, created then extended
           OPEN OUTPUT SQ.
           MOVE "S2" TO SQ-REC. WRITE SQ-REC.
           MOVE "S1" TO SQ-REC. WRITE SQ-REC.
           CLOSE SQ.
           OPEN EXTEND SQ.
           MOVE "S0" TO SQ-REC. WRITE SQ-REC.
           CLOSE SQ.
           OPEN INPUT SQ.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ SQ
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "SQ:" SQ-REC
               END-READ
           END-PERFORM.
           CLOSE SQ.
      *> GR1 + GR2 b) — relative file built at RRN 5, 2, 9
           OPEN OUTPUT RLW.
           MOVE 5 TO RKW. MOVE "R5" TO RLW-REC. WRITE RLW-REC.
           MOVE 2 TO RKW. MOVE "R2" TO RLW-REC. WRITE RLW-REC.
           MOVE 9 TO RKW. MOVE "R9" TO RLW-REC. WRITE RLW-REC.
           CLOSE RLW.
           OPEN INPUT RL.
           MOVE 9 TO RK.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ RL
                   AT END MOVE "Y" TO WS-EOF
                          DISPLAY "RL:END"
                   NOT AT END DISPLAY "RL:" RL-REC " " RK
               END-READ
           END-PERFORM.
           CLOSE RL.
      *> GR2 c) — indexed file built out of key order
           OPEN OUTPUT IXW.
           MOVE "C1" TO IXW-REC. WRITE IXW-REC.
           MOVE "A3" TO IXW-REC. WRITE IXW-REC.
           MOVE "B2" TO IXW-REC. WRITE IXW-REC.
           CLOSE IXW.
           OPEN INPUT IX.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ IX
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "IX:" IX-REC
               END-READ
           END-PERFORM.
           MOVE LOW-VALUE TO IX-ALT.
           START IX KEY IS NOT LESS THAN IX-ALT.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ IX
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "IX:" IX-REC
               END-READ
           END-PERFORM.
           CLOSE IX.
      *> GR1 — an indexed file with no ACCESS clause refuses an
      *>   out-of-order WRITE
           OPEN OUTPUT IY.
           MOVE "C3" TO IY-REC.
           WRITE IY-REC INVALID KEY CONTINUE END-WRITE.
           MOVE IY-ST TO IY-ST1.
           MOVE "A1" TO IY-REC.
           WRITE IY-REC INVALID KEY CONTINUE END-WRITE.
           DISPLAY "IY:" IY-ST1 " " IY-ST.
           CLOSE IY.
           GOBACK.
       END PROGRAM L1C12J.
      *>--- test
      *> id: l1c12_access_mode_random_dynamic
      *> rules: [GR-12.4.5.5.3-3, GR-12.4.5.5.3-4, FMT-12.4.5.5.1]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:12.4.5.5.1 / §2023:12.4.5.5.3 GR3/GR4 — ACCESS MODE
      *>   spellings; random and dynamic access
      *> Format: ACCESS MODE IS { SEQUENTIAL | RANDOM | DYNAMIC },
      *>   only ACCESS and the three modes
      *> underlined, so MODE and IS are optional words.  Written
      *>   below: "ACCESS MODE IS SEQUENTIAL",
      *> "ACCESS RANDOM", "ACCESS MODE IS RANDOM", "ACCESS IS
      *>   DYNAMIC", "ACCESS MODE DYNAMIC".
      *>   cite.py --check 12.4.5.5.1 "ACCESS"  -> OK  §2023:12.4.5.5.1
      *>     (General format)
      *> GR3: "If the access mode is random: a) For a relative file,
      *>   the value of a relative key data item
      *> indicates the record to be accessed. b) For an indexed file,
      *>   the value of a record key data item
      *> indicates the record to be accessed."
      *>   cite.py -> OK  §2023:12.4.5.5.3 GR3a  (General rules)
      *>   cite.py -> OK  §2023:12.4.5.5.3 GR3b  (General rules)
      *> GR4: "If the access mode is dynamic, records in the file may
      *>   be accessed sequentially, randomly,
      *> or both."
      *>   cite.py --check 12.4.5.5.3 "If the access mode is dynamic,
      *>     records in the file may be accessed
      *>     sequentially, randomly, or both."  -> OK  §2023:12.4.5.5.3 GR4
      *>       (General rules)
      *> §2023:14.9.51.4 GR29b (WRITE, relative, random/dynamic): "prior
      *>   to the execution of the WRITE
      *> statement the value of the relative key data item shall be
      *>   initialized by the runtime element
      *> with the relative record number to be associated with the
      *>   record"  -> cite.py OK §2023:14.9.51.4 GR29
      *> §2023:9.1.13.5 GR3a: I-O status 23 exists because "an attempt is
      *>   made to randomly access a record
      *> that does not exist in the physical file"  -> cite.py OK
      *>   §2023:9.1.13.5 3) a)
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   SQ  (ACCESS MODE IS SEQUENTIAL): writes Q1,Q2 and reads
      *>     them back in order  => SQ:Q1 / SQ:Q2
      *>   RLR (ACCESS RANDOM, relative): WRITE at RK1 = 5, 2, 9 (GR29
      *>     b).  READ with RK1=9 selects the
      *>       record at RRN 9 (GR3 a)
      *>         => RLR:R9 00
      *>       READ with RK1=3: no such record -> INVALID KEY, '23'
      *>         => RLR:INV 23
      *>   IXR (ACCESS MODE IS RANDOM, indexed): WRITE C1,A3,B2 out of
      *>     key order (random access imposes
      *>       no order).  READ with IXR-KEY="B" selects B2 (GR3 b)
      *>         => IXR:B2 00
      *>       READ with IXR-KEY="Z": no such record -> '23'
      *>         => IXR:INV 23
      *>   IXD (ACCESS IS DYNAMIC, indexed): WRITE C1,A3,B2 all
      *>     succeed (random WRITEs) => IXD:W 00 00 00
      *>       random READ KEY IS IXD-KEY with "B" -> B2, then
      *>         sequential READ NEXT from there -> C1, and
      *>       READ NEXT again -> AT END (GR4, both on one open)
      *>         => IXD:B2 / IXD:C1 /
      *>            IXD:END
      *>   RLD (ACCESS MODE DYNAMIC, relative, the RLR file): random
      *>     READ with RK2=2 -> R2 (GR4); READ
      *>       NEXT continues in ascending RRN -> R5 with RK2 = 05,
      *>         then R9 09 => RLD:R2  2 / RLD:R5  5 /
      *>       RLD:R9  9
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C12K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "L1C12K.SQ"
               ACCESS MODE IS SEQUENTIAL.
           SELECT RLR ASSIGN TO "L1C12K.RL"
               ORGANIZATION IS RELATIVE
               ACCESS RANDOM
               RELATIVE KEY IS RK1
               FILE STATUS IS RLR-ST.
           SELECT RLD ASSIGN TO "L1C12K.RL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE DYNAMIC
               RELATIVE KEY IS RK2
               FILE STATUS IS RLD-ST.
           SELECT IXR ASSIGN TO "L1C12K.IXR"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IXR-KEY
               FILE STATUS IS IXR-ST.
           SELECT IXD ASSIGN TO "L1C12K.IXD"
               ORGANIZATION IS INDEXED
               ACCESS IS DYNAMIC
               RECORD KEY IS IXD-KEY
               FILE STATUS IS IXD-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ.
       01  SQ-REC      PIC X(2).
       FD  RLR.
       01  RLR-REC     PIC X(2).
       FD  RLD.
       01  RLD-REC     PIC X(2).
       FD  IXR.
       01  IXR-REC.
           02  IXR-KEY PIC X.
           02  IXR-VAL PIC X.
       FD  IXD.
       01  IXD-REC.
           02  IXD-KEY PIC X.
           02  IXD-VAL PIC X.
       WORKING-STORAGE SECTION.
       01  RLR-ST      PIC XX.
       01  RLD-ST      PIC XX.
       01  IXR-ST      PIC XX.
       01  IXD-ST      PIC XX.
       01  ST-1        PIC XX.
       01  ST-2        PIC XX.
       01  RK1         PIC 99.
       01  RK2         PIC 99.
       01  WS-EOF      PIC X.
       01  RK2-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT SQ.
           MOVE "Q1" TO SQ-REC. WRITE SQ-REC.
           MOVE "Q2" TO SQ-REC. WRITE SQ-REC.
           CLOSE SQ.
           OPEN INPUT SQ.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ SQ
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "SQ:" SQ-REC
               END-READ
           END-PERFORM.
           CLOSE SQ.
      *> GR3 a) — relative, random
           OPEN OUTPUT RLR.
           MOVE 5 TO RK1. MOVE "R5" TO RLR-REC.
           WRITE RLR-REC INVALID KEY DISPLAY "RLR:W?" END-WRITE.
           MOVE 2 TO RK1. MOVE "R2" TO RLR-REC.
           WRITE RLR-REC INVALID KEY DISPLAY "RLR:W?" END-WRITE.
           MOVE 9 TO RK1. MOVE "R9" TO RLR-REC.
           WRITE RLR-REC INVALID KEY DISPLAY "RLR:W?" END-WRITE.
           CLOSE RLR.
           OPEN INPUT RLR.
           MOVE 9 TO RK1.
           READ RLR
               INVALID KEY DISPLAY "RLR:INV " RLR-ST
               NOT INVALID KEY DISPLAY "RLR:" RLR-REC " " RLR-ST
           END-READ.
           MOVE 3 TO RK1.
           READ RLR
               INVALID KEY DISPLAY "RLR:INV " RLR-ST
               NOT INVALID KEY DISPLAY "RLR:" RLR-REC " " RLR-ST
           END-READ.
           CLOSE RLR.
      *> GR3 b) — indexed, random
           OPEN OUTPUT IXR.
           MOVE "C1" TO IXR-REC.
           WRITE IXR-REC INVALID KEY DISPLAY "IXR:W?" END-WRITE.
           MOVE "A3" TO IXR-REC.
           WRITE IXR-REC INVALID KEY DISPLAY "IXR:W?" END-WRITE.
           MOVE "B2" TO IXR-REC.
           WRITE IXR-REC INVALID KEY DISPLAY "IXR:W?" END-WRITE.
           CLOSE IXR.
           OPEN INPUT IXR.
           MOVE "B" TO IXR-KEY.
           READ IXR
               INVALID KEY DISPLAY "IXR:INV " IXR-ST
               NOT INVALID KEY DISPLAY "IXR:" IXR-REC " " IXR-ST
           END-READ.
           MOVE "Z" TO IXR-KEY.
           READ IXR
               INVALID KEY DISPLAY "IXR:INV " IXR-ST
               NOT INVALID KEY DISPLAY "IXR:" IXR-REC " " IXR-ST
           END-READ.
           CLOSE IXR.
      *> GR4 — indexed, dynamic: random and sequential on one open
           OPEN OUTPUT IXD.
           MOVE "C1" TO IXD-REC.
           WRITE IXD-REC INVALID KEY CONTINUE END-WRITE.
           MOVE IXD-ST TO ST-1.
           MOVE "A3" TO IXD-REC.
           WRITE IXD-REC INVALID KEY CONTINUE END-WRITE.
           MOVE IXD-ST TO ST-2.
           MOVE "B2" TO IXD-REC.
           WRITE IXD-REC INVALID KEY CONTINUE END-WRITE.
           DISPLAY "IXD:W " ST-1 " " ST-2 " " IXD-ST.
           CLOSE IXD.
           OPEN INPUT IXD.
           MOVE "B" TO IXD-KEY.
           READ IXD KEY IS IXD-KEY
               INVALID KEY DISPLAY "IXD:INV " IXD-ST
               NOT INVALID KEY DISPLAY "IXD:" IXD-REC
           END-READ.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ IXD NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                          DISPLAY "IXD:END"
                   NOT AT END DISPLAY "IXD:" IXD-REC
               END-READ
           END-PERFORM.
           CLOSE IXD.
      *> GR4 — relative, dynamic, on the file RLR built
           OPEN INPUT RLD.
           MOVE 2 TO RK2.
           READ RLD
               INVALID KEY DISPLAY "RLD:INV " RLD-ST
               NOT INVALID KEY
               MOVE RK2 TO RK2-E
               DISPLAY "RLD:" RLD-REC " " RK2-E
           END-READ.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ RLD NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                   MOVE RK2 TO RK2-E
                   DISPLAY "RLD:" RLD-REC " " RK2-E
               END-READ
           END-PERFORM.
           CLOSE RLD.
           EXIT PROGRAM.
       END PROGRAM L1C12K.
      *>--- test
      *> id: l1c11-select-not-first
      *> rules: [SR-12.4.5.2-1]
      *> portable: unverified
      *>---
      *> ISO §2023:12.4.5.2 SR1 — the SELECT clause shall be first
      *> Rule: "The SELECT clause shall be specified first in the file
      *>   control entry."
      *>   cite.py --check 12.4.5.2 "The SELECT clause shall be
      *>   specified first in the file control entry."
      *>   -> OK  §2023:12.4.5.2 SR1  (Syntax rules)
      *> The file control entry for F-OUT opens with its ASSIGN clause
      *> and names the file in a SELECT clause written second; the
      *> same entry with SELECT first is legal, so the only defect is
      *> the clause order this rule forbids. Pure-syntax rule: the
      *> expected diagnostic is the parser's unexpected-token error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           ASSIGN TO "L1C11N1.DAT" SELECT F-OUT.
       DATA DIVISION.
       FILE SECTION.
       FD F-OUT.
       01 OUT-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-OUT.
           CLOSE F-OUT.
           STOP RUN.
      *>--- test
      *> id: l1c11_select_clause_any_order
      *> rules: [SR-12.4.5.2-1, 1985-SR-VII.2.3.3-1, 1985-SR-VIII.2.3.3-1, 1985-SR-IX.2.3.3-1, 1985-SR-XIII.2.3.3-1]
      *> accept: [85]
      *>---
      *> ISO §2023:12.4.5.2 SR1 — clauses after SELECT in any order
      *> Rule: "The SELECT clause shall be specified first in the file
      *>   control entry. The clauses that follow the SELECT clause may
      *>   appear in any order."
      *>   cite.py --check 12.4.5.2 "The SELECT clause shall be
      *>   specified first in the file control entry. The clauses that
      *>   follow the SELECT clause may appear in any order."
      *>   -> OK  §2023:12.4.5.2 SR1  (Syntax rules)
      *> F-IX writes its clauses in the REVERSE of the printed order
      *> (FILE STATUS, RECORD KEY, ACCESS MODE, ORGANIZATION, ASSIGN).
      *> F-SQ puts ASSIGN last after ORGANIZATION and FILE STATUS.
      *> F-RD names the same physical file as F-SQ with the clauses in
      *> printed order, so it reads what F-SQ wrote only if the
      *> trailing ASSIGN clause of F-SQ took effect.
      *> Every clause must take effect wherever it is written:
      *>   IX-OPEN=00   OPEN OUTPUT of the indexed file: success 00.
      *>   IX-W2=00     WRITE key K2: success.
      *>   IX-W1=00     WRITE key K1: success.
      *>   IX-DUP=22    WRITE of K1 again: RECORD KEY is honoured, so a
      *>                duplicate prime key is an invalid key (22), and
      *>                FILE STATUS (written first) receives it.
      *>   IX-R=K1ONE   random READ by key K1 (ACCESS DYNAMIC) finds
      *>                the record written with that key.
      *>   IX-NX=K2TWO  READ NEXT continues in key order (INDEXED).
      *>   IX-MISS=23   random READ of key K9: no record, status 23.
      *>   SQ=00        OPEN OUTPUT / WRITE / CLOSE of F-SQ: 00.
      *>   RD=HELLO     F-RD (same ASSIGN literal) reads F-SQ's record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-IX
               FILE STATUS IS IX-ST
               RECORD KEY IS IX-KEY
               ACCESS MODE IS DYNAMIC
               ORGANIZATION IS INDEXED
               ASSIGN TO "L1C11A.IDX".
           SELECT F-SQ
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SQ-ST
               ASSIGN TO "L1C11A.DAT".
           SELECT F-RD ASSIGN TO "L1C11A.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS RD-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-IX.
       01 IX-REC.
          05 IX-KEY  PIC XX.
          05 IX-DATA PIC X(3).
       FD F-SQ.
       01 SQ-REC PIC X(5).
       FD F-RD.
       01 RD-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 IX-ST PIC XX.
       01 SQ-ST PIC XX.
       01 RD-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-IX.
           DISPLAY "IX-OPEN=" IX-ST.
           MOVE "K2TWO" TO IX-REC.
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           .
           DISPLAY "IX-W2=" IX-ST.
           MOVE "K1ONE" TO IX-REC.
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           .
           DISPLAY "IX-W1=" IX-ST.
           MOVE "K1XXX" TO IX-REC.
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE.
           DISPLAY "IX-DUP=" IX-ST.
           CLOSE F-IX.
           OPEN INPUT F-IX.
           MOVE "K1" TO IX-KEY.
           READ F-IX KEY IS IX-KEY INVALID KEY CONTINUE END-READ.
           DISPLAY "IX-R=" IX-REC.
           READ F-IX NEXT RECORD AT END CONTINUE END-READ.
           DISPLAY "IX-NX=" IX-REC.
           MOVE "K9" TO IX-KEY.
           READ F-IX KEY IS IX-KEY INVALID KEY CONTINUE END-READ.
           DISPLAY "IX-MISS=" IX-ST.
           CLOSE F-IX.
           OPEN OUTPUT F-SQ.
           MOVE "HELLO" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE F-SQ.
           DISPLAY "SQ=" SQ-ST.
           OPEN INPUT F-RD.
           READ F-RD AT END MOVE "EOF" TO RD-REC END-READ.
           DISPLAY "RD=" RD-REC.
           CLOSE F-RD.
           EXIT PROGRAM.
       END PROGRAM L1C11A.
      *>--- test
      *> id: pb773_legal_file_control_entries_85
      *> rules: [SR-12.4.5.2-11, SR-12.4.5.2-13, SR-12.4.5.6.3-4, 1985-GR-VIII.2.3.4-5, 1985-SR-XI.2.3.3-1, 1985-SR-XIII.2.3.3-2, 1985-SR-XIII.2.3.3-4, 1985-GR-XIII.2.3.4-4, 1985-SR-XIII.3.2.3-3]
      *> accept: [85]
      *>---
      *> ISO 1989:2023 12.4.5.2 SR11 / SR13 and 12.4.5.6.3 SR3 / SR4 - the LEGAL twin of the pb773-*
      *> and pb1073-* negatives, and the over-rejection guard on the rows they add (kb/Work PB773,
      *> PB1073). Every shape those rows could get wrong is here and must BIND AND RUN:
      *>   - a SEQUENTIAL file whose entry writes the clauses 12.4.5.1 prints in Formats 1 to 3
      *>     together - ACCESS MODE IS SEQUENTIAL and FILE STATUS. SR13 refuses them ON AN SD only,
      *>     so on an FD they are Format 3 and must draw nothing.
      *>   - an INDEXED file with a FILE STATUS clause and TWO alternate record keys, none of which
      *>     has the leftmost byte position of the prime key or of the other alternate (SR4): the
      *>     prime key is the group IX-KEY (bytes 1-4), IX-A1 is its SECOND half (byte 3, inside the
      *>     prime key but not its leftmost byte) and IX-A2 is the item after the group (byte 5).
      *>   - a sort-merge file whose SD entry is exactly 12.4.5.1 Format 4, ASSIGN and nothing else.
      *> DERIVATION - every expected line follows from the rules, nothing from the compiler:
      *>  - 9.1.8.2: the order of a sequential READ NEXT on an indexed file is ascending on the
      *>    key of reference, which defaults to the prime key (14.9.30.4 GR31), so the records
      *>    written in the order BBDD, CCAA, AABB are read AABB, BBDD, CCAA.
      *>  - 14.9.30.4 GR30 and GR32: a READ with the KEY phrase makes IX-A1 the key of reference and
      *>    returns the record whose IX-A1 value equals the one moved in. IX-A1 is bytes 3-4 of the
      *>    record: AA (CCAA), BB (AABB), DD (BBDD), so "BB" returns the record whose prime key is
      *>    AABB.
      *>  - 14.9.40.4 GR8 a): SORT's ASCENDING key returns the lower key value first, so the drain
      *>    prints S=1 then S=2 from records released in the order 2, 1.
      *>  - The sequential file is written with one record and read back verbatim: SEQ=HELLO, and
      *>    both FILE STATUS data items read "00" after a successful statement (9.1.13.2 item 1,
      *>    I-O status = 00).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB773LEGALENTRIES85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb773legal-sq.dat"
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-FS1.
           SELECT IXF ASSIGN TO "pb773legal-ix.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-A1
               ALTERNATE RECORD KEY IS IX-A2 WITH DUPLICATES
               FILE STATUS IS WS-FS2.
           SELECT SRT ASSIGN TO "pb773legal-srt.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(5).
       FD IXF.
       01 IX-REC.
          05 IX-KEY.
             10 IX-K1 PIC X(2).
             10 IX-A1 PIC X(2).
          05 IX-A2 PIC X(2).
          05 IX-DATA PIC X(2).
       SD SRT.
       01 SR-REC.
          05 SR-K PIC 9.
          05 SR-T PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-FS1 PIC XX.
       01 WS-FS2 PIC XX.
       01 WS-EOF PIC 9 VALUE 0.
       01 WS-SEOF PIC X VALUE "N".
       01  SR-K-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQF.
           MOVE "HELLO" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQF.
           OPEN INPUT SQF.
           READ SQF AT END CONTINUE END-READ.
           DISPLAY "SEQ=" SQ-REC " FS=" WS-FS1.
           CLOSE SQF.
           OPEN OUTPUT IXF.
           MOVE "BBDD" TO IX-KEY.
           MOVE "Y1" TO IX-A2.
           MOVE "TW" TO IX-DATA.
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           .
           MOVE "CCAA" TO IX-KEY.
           MOVE "Y2" TO IX-A2.
           MOVE "TR" TO IX-DATA.
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           .
           MOVE "AABB" TO IX-KEY.
           MOVE "Y3" TO IX-A2.
           MOVE "ON" TO IX-DATA.
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           .
           CLOSE IXF.
           OPEN INPUT IXF.
           DISPLAY "PRIME WALK:".
           PERFORM UNTIL WS-EOF = 1
               READ IXF NEXT
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "  " IX-KEY " " IX-A2 " " IX-DATA
               END-READ
           END-PERFORM.
           MOVE "BB" TO IX-A1.
           READ IXF KEY IS IX-A1
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY "ALT BB=" IX-KEY " FS=" WS-FS2
           END-READ.
           CLOSE IXF.
           SORT SRT ON ASCENDING KEY SR-K
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           DISPLAY "DONE".
           EXIT PROGRAM.
       FEED.
           MOVE 2 TO SR-K MOVE "BBB" TO SR-T RELEASE SR-REC.
           MOVE 1 TO SR-K MOVE "AAA" TO SR-T RELEASE SR-REC.
       DRAIN.
           PERFORM UNTIL WS-SEOF = "Y"
               RETURN SRT RECORD
                   AT END MOVE "Y" TO WS-SEOF
                   NOT AT END
                   MOVE SR-K TO SR-K-E
                   DISPLAY "S=" SR-K-E " " SR-T
               END-RETURN
           END-PERFORM.
       END PROGRAM PB773LEGALENTRIES85.
      *>--- test
      *> id: pb5071_sort_merge_entry_organization
      *> rules: [SR-12.4.5.2-13]
      *> accept: [2002, 2014, 2023]
      *>---
      *> kb/Work PB5071. §2023:12.4.5.1 Format 4 (sort-merge) prints
      *> SELECT [OPTIONAL] file-name-1 ASSIGN ... [[ORGANIZATION IS]
      *> SEQUENTIAL], and §2023:12.4.5.2 SR13 makes it the entry of a
      *> file an SD describes, so the entry below is legal from 2002
      *> (the 1985 entry, SELECT and ASSIGN only, refuses it:
      *> 1985-SR-XI_2_3_3-2). The SORT releases 2 then 1 and the
      *> ASCENDING key returns 1 first (§2023:14.9.40.4 GR8a, so the
      *> program displays S=1, S=2; a compiler that refuses the entry
      *> fails.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5071SO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL SRT ASSIGN TO "P5071SO"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SR-REC.
           05  SR-K PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRT ON ASCENDING KEY SR-K
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           GOBACK.
       FEED.
           MOVE "2" TO SR-K.
           RELEASE SR-REC.
           MOVE "1" TO SR-K.
           RELEASE SR-REC.
       DRAIN.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRT RECORD
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "S=" SR-K
               END-RETURN
           END-PERFORM.
       END PROGRAM P5071SO.
      *>--- test
      *> id: w73b-pb1077-select-twice
      *> rules: [SR-12.4.5.2-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1077 - ISO 12.4.5.2 SR2: "A given file-name may be
      *> specified in only one SELECT clause within a factory, function,
      *> object, or program." F1 is selected twice. Before the fix the
      *> second entry silently replaced the first and the program wrote
      *> b1.dat only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73BSR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "w73b_a1.dat".
           SELECT F1 ASSIGN TO "w73b_b1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1.
           MOVE "X" TO R1.
           WRITE R1.
           CLOSE F1.
           STOP RUN.
      *>--- test
      *> id: w73b_pb1077_select_scope_per_program
      *> rules: [SR-12.4.5.2-2, SR-12.4.5.2-3]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1077 - ISO 12.4.5.2 SR2 and SR3 are scoped to ONE
      *> program: "A given file-name may be specified in only one SELECT
      *> clause within a factory, function, object, or program", and each
      *> SELECT needs an FD or SD "in the file section of the ... program
      *> in which the SELECT clause is specified". The containing program
      *> and the contained program below each select their own F with
      *> their own FD, and the containing program pairs a sort file with
      *> its SD. Every pairing is legal, so the program compiles and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73BSCOPE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "w73b_scope_outer.dat".
           SELECT S ASSIGN TO "w73b_scope_sort.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(8).
       SD S.
       01 SR PIC X(8).
       PROCEDURE DIVISION.
       PB4305-LEAD.
           OPEN OUTPUT F.
           MOVE "OUTER" TO FR.
           WRITE FR.
           CLOSE F.
           CALL "W73BSCOPEIN".
           OPEN INPUT F.
           READ F AT END CONTINUE END-READ
           .
           DISPLAY "OUTER-READ=" FR.
           CLOSE F.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73BSCOPEIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "w73b_scope_inner.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(8).
       PROCEDURE DIVISION.
       PB4305-LEAD.
           OPEN OUTPUT F.
           MOVE "INNER" TO FR.
           WRITE FR.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END CONTINUE END-READ
           .
           DISPLAY "INNER-READ=" FR.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM W73BSCOPEIN.
       END PROGRAM W73BSCOPE.
      *>--- test
      *> id: pb1078-assign-literal-shape
      *> rules: [SR-12.4.5.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB1078 - ISO 12.4.5.2 SR4: "Literal-1 shall be an
      *>   alphanumeric literal and shall be neither a figurative
      *>   constant nor a zero-length literal." Both refused forms below
      *>   are COBOL2645 at every edition (the zero-length literal used
      *>   to compile and OPEN then answered status 30).
      *> cite.py --check 12.4.5.2 "Literal-1 shall be an alphanumeric
      *>   literal and shall be neither a figurative constant nor a
      *>   zero-length literal" -> OK  12.4.5.2 4)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1078N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "".
           SELECT F2 ASSIGN TO SPACE.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       FD F2.
       01 R2 PIC X(3).
       PROCEDURE DIVISION.
           STOP RUN.
