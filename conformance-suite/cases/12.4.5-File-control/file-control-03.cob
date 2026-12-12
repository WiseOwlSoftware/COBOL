      *>--- conformance-file
      *> source-format: fixed
      *>---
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
      *>--- test
      *> id: pb2500-assign-constant-numeric
      *> rules: [SR-12.4.5.2-4, SR-13.10.3-2, GR-13.10.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB2500 - ISO 12.4.5.2 SR4: "Literal-1 shall be an
      *>   alphanumeric literal and shall be neither a figurative
      *>   constant nor a zero-length literal." A constant-name written
      *> as the ASSIGN operand is literal-1 as if written (13.10.4 GR1),
      *> so a constant that stands for a NUMERIC literal violates SR4:
      *> COBOL2645, naming the constant. (The word is no longer read
      *> as device-name-1 once the program declares it a constant.)
      *>   cite.py --check 12.4.5.2 "Literal-1 shall be an alphanumeric
      *>     literal and shall be neither a figurative constant nor a
      *>     zero-length literal" -> OK 12.4.5.2 4)
      *>   cite.py --check 13.10.4 "as if literal-1" -> OK 13.10.4 1)
      *> The 2002, 2014 and 2023 editions refuse it; at 85 the constant
      *> entry itself is refused first (pb2500-assign-constant-below-2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2500NUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WR ASSIGN TO PB2500KN
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  WR.
       01  WR-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  PB2500KN CONSTANT AS 5.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb6074_assign_to_null_first_of_two_operands
      *> rules: [SR-12.4.5.2-5]
      *> portable: unverified
      *>---
      *> kb/Work PB6074 item 10 (PB5802): the two-operand ASSIGN TO message names what the first operand IS. NULL is
      *>   parsed as the predefined NULL at every edition; below COBOL-2002 it is a free word, implementor-name-1
      *>   (§1985:VII.2.3.3 SR3, cite.py: OK; kb/Work PB5802), and from 2002 the reserved predefined address, never a
      *>   literal. The list "NULL "p6074.dat"" is refused at every edition because the implementor allows only a
      *>   device class before the file's name (§2023:12.4.5.2 SR5, which leaves device-name-1 and literal-1 to the
      *>   implementor; docs/conformance/7/DOC-A.1-71.md), and the refusal says "here 'NULL' is not a device class",
      *>   which is what the diagnostics file expects. The text used to call the first operand "a literal".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6074N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO NULL "p6074.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb829_assign_device_class
      *> rules: [SR-12.4.5.2-5, FMT-12.4.5.1, DOC-A.1-71, 1985-FMT-VII.2.4.2, 1985-SR-VIII.2.3.3-3, 1985-GR-VIII.2.3.4-5, 1985-SR-IX.2.3.3-3, 1985-GR-IX.2.3.4-6, 1985-FMT-IX.2.4.2, 1985-SR-XIII.2.3.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB829 (finisher) - ISO 12.4.5.1 prints the ASSIGN clause's TO phrase as a LIST,
      *>   ASSIGN [TO] {device-name-1 | literal-1} ...
      *> with the ellipsis on the inner brace pair, and ISO 12.4.5.2 SR5 leaves "the meaning and rules
      *> for the allowable specification of device-name-1 and the value of literal-1" to the implementor.
      *> WiseOwl COBOL's determination (docs/CONFORMANCE.md section 7, DOC-A.1-71, following GnuCOBOL): ONE
      *> operand names the file, or a device class (DISK or PRINTER) is followed by ONE operand naming
      *> the file.  The second operand was a COBOL0308 parse error before.
      *> The witness: F1 (DISK + literal) and F3 (the literal alone) are the SAME physical file, and so
      *> are F2 (PRINTER + word) and F4 (the word alone) - the device class selects nothing further.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829AS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK "pb829as1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN PRINTER PB829AS2
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "pb829as1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F4 ASSIGN TO PB829AS2
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(8).
       FD  F2.
       01  R2 PIC X(8).
       FD  F3.
       01  R3 PIC X(8).
       FD  F4.
       01  R4 PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           MOVE "DISKREC1" TO R1.
           WRITE R1.
           MOVE "PRINTREC" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           OPEN INPUT F3 F4.
           READ F3 AT END MOVE "EOF" TO R3.
           READ F4 AT END MOVE "EOF" TO R4.
           DISPLAY "F3=[" R3 "] F4=[" R4 "]".
           CLOSE F3 F4.
           EXIT PROGRAM.
       END PROGRAM PB829AS.
      *>--- test
      *> id: pb5871-assign-using-alphabetic-refused
      *> rules: [SR-12.4.5.2-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5871 - §2023:12.4.5.2 SR7: "Data-name-1 shall
      *>   reference an alphanumeric data item and shall not be
      *>   subordinate to the file description entry for file-name-1."
      *>   WS-ALPHA is PIC A, category alphabetic, a category of its
      *>   own (§2023:8.5.2.1 Table 2), and from COBOL-2014 on no
      *>   sentence treats an alphabetic item as alphanumeric
      *>   (§2014:E.2). Expected: COBOL1810 at 2014 and 2023; the 2002
      *>   twin pb5871-assign-using-alphabetic-2002 accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5871R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F4 ASSIGN USING WS-ALPHA.
       DATA DIVISION.
       FILE SECTION.
       FD  F4.
       01  R4          PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-ALPHA    PIC A(11) VALUE "PB5871RSGNA".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F4.
           MOVE "FOUR" TO R4.
           WRITE R4.
           CLOSE F4.
           MOVE SPACES TO R4.
           OPEN INPUT F4.
           READ F4 AT END DISPLAY "F4 EMPTY".
           DISPLAY "F4 ALPHABETIC " R4.
           CLOSE F4.
           STOP RUN.
      *>--- test
      *> id: pb6993_assign_using_subscript_not_literal
      *> rules: [SR-12.4.5.2-7]
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the ASSIGN USING subscript is a data-name, not
      *> an integer literal: WiseOwl COBOL requires each subscript of a
      *> data-name-n clause operand to be an integer literal
      *> (docs/conformance, D-CLAUSE-SUBSCRIPT), COBOL7354.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN USING F-NAME (I)
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 2.
       01 NAMES.
          05 F-NAME PIC X(11) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
