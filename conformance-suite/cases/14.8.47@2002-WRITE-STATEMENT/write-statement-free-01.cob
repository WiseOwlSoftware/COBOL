*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: format_write_longer_than_record_clause_allows
*> rules: [2002-GR-14.8.47.3-14]
*> accept: [2002]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> 14.8.47.3 GR14 (2002): "The number of bytes in the runtime representation of literal-1, the data item referenced by identifier-1, or the record referenced by record-name-1 after any
*> changes made to the record length by the FORMAT clause shall not be larger than the largest or smaller than the smallest number of bytes allowed by the RECORD IS VARYING clause
*> ... If this rule is violated, the execution of the WRITE statement is unsuccessful and the I-O status of the write file connector is set to '44'." The record of F is
*> 4 + 2 bytes in the record area, inside 1 TO 8, but formats to more than 8 (a sign and seven digits, then a sign and three digits): status 44. G's record formats to a
*> sign and three digits, four characters: status 00.
IDENTIFICATION DIVISION.
PROGRAM-ID. F44a.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "f44af.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
    SELECT G ASSIGN TO "f44ag.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS GS.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
    FORMAT NUMERIC DATA.
01 F-REC.
    05 F-BIG   PIC S9(7) COMP-3.
    05 F-SMALL PIC S9(3) COMP-3.
FD G RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
    FORMAT NUMERIC DATA.
01 G-REC.
    05 G-SMALL PIC S9(3) COMP-3.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 GS PIC XX.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F G.
    MOVE 1234567 TO F-BIG.
    MOVE 123 TO F-SMALL.
    WRITE F-REC.
    DISPLAY "LONG " FS.
    MOVE 123 TO G-SMALL.
    WRITE G-REC.
    DISPLAY "SHORT " GS.
    CLOSE F G.
    GOBACK.
END PROGRAM F44a.
*>--- test
*> id: pb5579_relative_write_rewrite_2002
*> rules: [2002-GR-14.8.47.3-4, 2002-GR-14.8.47.3-7, 2002-GR-14.8.33.3-19]
*> accept: [2002]
*> portable: unverified
*>---
*> kb/Work PB5579 - plain WRITE and REWRITE rules of a RELATIVE file at COBOL-2002, each read from the 2002 text
*> (cite.py --check, each OK):
*>   §2002:14.8.47.3 GR4 "The figurative constant SPACE when specified in the WRITE statement references one
*>     alphanumeric space character": WRITE record-name-1 FROM SPACE is the MOVE of that one character to the record
*>     (§2002:14.8.47.3 GR3), which repeats it over the whole record, so the record that held XXXXXX reads back as six
*>     spaces (S1, between the brackets).
*>   §2002:14.8.33.3 GR19 "The number of bytes in the runtime representation of literal-1, the data item referenced by
*>     identifier-1, or the record referenced by record-name-1 after any changes made to the record length by the FORMAT
*>     clause shall not be larger than the largest or smaller than the smallest number of bytes allowed by the RECORD IS
*>     VARYING clause": with RECORD VARYING FROM 2 TO 6, a REWRITE of 1 byte (V1) and of 7 bytes (V2) is '44' and leaves
*>     the record as it was (V3 reads 4 bytes back), and one of 3 bytes is '00' (V4, V5).
*>   §2002:14.8.47.3 GR7 "If the locking mode of the write file connector is single record locking, any record lock
*>     associated with that file connector is released by the execution of the WRITE statement": connector A (LOCK MODE
*>     AUTOMATIC, single record locking) reads record 1 and so locks it; connector B's READ of record 1 is then a record
*>     operation conflict (L1, '51', §2002:9.1.12.7); after A's WRITE of record 5 the lock is released and B reads record 1
*>     (L2, '00').
*> Each leg can fail: a record holding X where the SPACE MOVE belongs, a status other than the one the rule names, or a
*> lock still held after the WRITE.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5579RW.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RL ASSIGN TO "pb5579rl.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS RK
        FILE STATUS IS FS-RL.
    SELECT LA ASSIGN TO "pb5579lk.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM
        RELATIVE KEY IS KA
        LOCK MODE IS AUTOMATIC
        SHARING WITH ALL OTHER
        FILE STATUS IS FS-LA.
    SELECT LB ASSIGN TO "pb5579lk.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM
        RELATIVE KEY IS KB
        LOCK MODE IS AUTOMATIC
        SHARING WITH ALL OTHER
        FILE STATUS IS FS-LB.
DATA DIVISION.
FILE SECTION.
FD RL
    RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS DEPENDING ON RL-LEN.
01 RL-REC PIC X(6).
FD LA.
01 LA-REC PIC X(4).
FD LB.
01 LB-REC PIC X(4).
WORKING-STORAGE SECTION.
01 RK PIC 9(4).
01 KA PIC 9(4).
01 KB PIC 9(4).
01 RL-LEN PIC 9(4).
01 FS-RL PIC XX.
01 FS-LA PIC XX.
01 FS-LB PIC XX.
PROCEDURE DIVISION.
MAIN.
*> WRITE GR4.
    OPEN OUTPUT RL
    MOVE 1 TO RK
    MOVE "XXXXXX" TO RL-REC
    MOVE 6 TO RL-LEN
    WRITE RL-REC FROM SPACE
    DISPLAY "W1 " FS-RL
    MOVE 2 TO RK
    MOVE "ABCD" TO RL-REC
    MOVE 4 TO RL-LEN
    WRITE RL-REC
    DISPLAY "W2 " FS-RL
    CLOSE RL
    OPEN I-O RL
    MOVE 1 TO RK
    MOVE ALL "Z" TO RL-REC
    READ RL
    DISPLAY "S1 [" RL-REC (1:RL-LEN) "] " RL-LEN " " FS-RL
*> REWRITE GR19.
    MOVE 2 TO RK
    READ RL
    MOVE 1 TO RL-LEN
    REWRITE RL-REC
        INVALID KEY DISPLAY "V1 INVALID " FS-RL
        NOT INVALID KEY DISPLAY "V1 NOT INVALID " FS-RL
    END-REWRITE
    DISPLAY "V1 " FS-RL
    MOVE 7 TO RL-LEN
    REWRITE RL-REC
        INVALID KEY DISPLAY "V2 INVALID " FS-RL
        NOT INVALID KEY DISPLAY "V2 NOT INVALID " FS-RL
    END-REWRITE
    DISPLAY "V2 " FS-RL
    MOVE SPACES TO RL-REC
    READ RL
    DISPLAY "V3 " RL-REC (1:RL-LEN) " " RL-LEN " " FS-RL
    MOVE "PQR" TO RL-REC
    MOVE 3 TO RL-LEN
    REWRITE RL-REC
    DISPLAY "V4 " FS-RL
    MOVE SPACES TO RL-REC
    READ RL
    DISPLAY "V5 " RL-REC (1:RL-LEN) " " RL-LEN " " FS-RL
    CLOSE RL
*> WRITE GR7.
    OPEN OUTPUT LA
    MOVE 1 TO KA
    MOVE "ONE " TO LA-REC
    WRITE LA-REC
    CLOSE LA
    OPEN I-O LA
    OPEN I-O LB
    MOVE 1 TO KA
    READ LA
    DISPLAY "L0 " LA-REC " " FS-LA
    MOVE 1 TO KB
    READ LB
    DISPLAY "L1 " FS-LB
    MOVE 5 TO KA
    MOVE "FIVE" TO LA-REC
    WRITE LA-REC
    DISPLAY "LW " FS-LA
    MOVE 1 TO KB
    READ LB
    DISPLAY "L2 " LB-REC " " FS-LB
    CLOSE LB
    CLOSE LA
    GOBACK.
END PROGRAM PB5579RW.
*>--- test
*> id: pb5620-write-2002-order-advancing-page
*> rules: [2002-SR-14.8.47.2-17]
*> portable: unverified
*>---
*> kb/Work PB5620 - §2002:14.8.47.2 SR17: "The phrases ADVANCING PAGE and END-OF-PAGE shall not both be specified in
*> a single WRITE statement." The WRITE is in the 2002 Format 1 order (§2002:14.8.47.1: the END-OF-PAGE phrase, then
*> WITH LOCK), which parses at --std 2002, so the refusal is SR17's and not the parser's. Expected: COBOL0861.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5620N1.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT LPF ASSIGN TO "pb5620n1.prt" ORGANIZATION SEQUENTIAL
        LOCK MODE IS MANUAL.
DATA DIVISION.
FILE SECTION.
FD LPF LINAGE IS 4 LINES.
01 P-REC PIC X(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT LPF
    MOVE "AAAA" TO P-REC
    WRITE P-REC AFTER ADVANCING PAGE
        AT END-OF-PAGE DISPLAY "EOP"
        WITH LOCK
    END-WRITE
    CLOSE LPF
    STOP RUN.
*>--- test
*> id: pb6488-s2-write-page-eop-2002
*> rules: [2002-SR-14.8.47.2-17]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb5620-write-2002-order-advancing-page, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
*> kb/Work PB5620 - §2002:14.8.47.2 SR17: "The phrases ADVANCING PAGE and END-OF-PAGE shall not both be specified in
*> a single WRITE statement." The WRITE is in the 2002 Format 1 order (§2002:14.8.47.1: the END-OF-PAGE phrase, then
*> WITH LOCK), which parses at --std 2002, so the refusal is SR17's and not the parser's. Expected: COBOL0861.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S2WRITEPAGEEOP2002.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT LPF ASSIGN TO "pb5620n1.prt" ORGANIZATION SEQUENTIAL
        LOCK MODE IS MANUAL.
DATA DIVISION.
FILE SECTION.
FD LPF LINAGE IS 4 LINES.
01 P-REC PIC X(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT LPF
    MOVE "AAAA" TO P-REC
    WRITE P-REC AFTER ADVANCING PAGE
        AT END-OF-PAGE DISPLAY "EOP"
        WITH LOCK
    END-WRITE
    CLOSE LPF
    STOP RUN.
*>--- test
*> id: pb5620-write-2002-order-no-linage
*> rules: [2002-SR-14.8.47.2-18]
*> portable: unverified
*>---
*> kb/Work PB5620 - §2002:14.8.47.2 SR18: "If the END-OF-PAGE or the NOT END-OF-PAGE phrase is specified, the LINAGE
*> clause shall be specified in the file description entry associated with the write file." LPF has no LINAGE clause,
*> and the WRITE is in the 2002 Format 1 order (§2002:14.8.47.1: the NOT AT EOP phrase, then RETRY and WITH NO LOCK),
*> which parses at --std 2002, so the refusal is SR18's and not the parser's. Expected: COBOL0860.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5620N2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT LPF ASSIGN TO "pb5620n2.prt" ORGANIZATION SEQUENTIAL
        LOCK MODE IS MANUAL.
DATA DIVISION.
FILE SECTION.
FD LPF.
01 P-REC PIC X(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT LPF
    MOVE "AAAA" TO P-REC
    WRITE P-REC AFTER ADVANCING 1 LINE
        NOT AT EOP DISPLAY "NOT EOP"
        RETRY 1 TIMES
        WITH NO LOCK
    END-WRITE
    CLOSE LPF
    STOP RUN.
*>--- test
*> id: pb6488-s2-write-eop-no-linage-2002
*> rules: [2002-SR-14.8.47.2-18]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb5620-write-2002-order-no-linage, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
*> kb/Work PB5620 - §2002:14.8.47.2 SR18: "If the END-OF-PAGE or the NOT END-OF-PAGE phrase is specified, the LINAGE
*> clause shall be specified in the file description entry associated with the write file." LPF has no LINAGE clause,
*> and the WRITE is in the 2002 Format 1 order (§2002:14.8.47.1: the NOT AT EOP phrase, then RETRY and WITH NO LOCK),
*> which parses at --std 2002, so the refusal is SR18's and not the parser's. Expected: COBOL0860.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S2WRITEEOPNOLINAGE2002.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT LPF ASSIGN TO "pb5620n2.prt" ORGANIZATION SEQUENTIAL
        LOCK MODE IS MANUAL.
DATA DIVISION.
FILE SECTION.
FD LPF.
01 P-REC PIC X(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT LPF
    MOVE "AAAA" TO P-REC
    WRITE P-REC AFTER ADVANCING 1 LINE
        NOT AT EOP DISPLAY "NOT EOP"
        RETRY 1 TIMES
        WITH NO LOCK
    END-WRITE
    CLOSE LPF
    STOP RUN.
*>--- test
*> id: pb5620_write_eop_before_lock_2002
*> rules: [2002-SR-14.8.47.2-2, 2002-SR-14.8.47.2-18, 2002-SR-14.8.47.2-19]
*> accept: [2002]
*> portable: unverified
*> constructs: [write-lock-phrases-after-end-of-page-2002]
*>---
*> kb/Work PB5620 - the 2002 Format 1 (sequential) WRITE writes its END-OF-PAGE phrases BEFORE [ retry-phrase ] and
*> WITH LOCK / WITH NO LOCK (§2002:14.8.47.1, rendered PDF page 580); 2014 moved the pair before them (§2014:E.2
*> "Through an editorial error, the LOCK and RETRY phrases were placed in an incorrect location in the syntax diagram
*> for the sequential format of the WRITE statement"). Every WRITE here is in the 2002 order, so each leg fails if
*> that order does not parse (it was COBOL2269 at --std 2002) or binds its phrases to the wrong statement.
*> THE RULES (cite.py --check, each OK):
*>   §2002:14.8.47.2 SR2 "If the organization of the write file is sequential, format 1 shall be specified."
*>   §2002:14.8.47.2 SR18 "If the END-OF-PAGE or the NOT END-OF-PAGE phrase is specified, the LINAGE clause shall be
*>     specified in the file description entry associated with the write file." - LPF has one, so each compiles.
*>   §2002:14.8.47.2 SR19 "The words END-OF-PAGE and EOP are equivalent." - WRITE 1 spells END-OF-PAGE, 2 and 3 EOP.
*> EXPECTED (§2002:13.16.32.3 GR7 c) and d): LINAGE-COUNTER is one after OPEN OUTPUT and is incremented by the
*> ADVANCING count, or by one when ADVANCING is not specified; §2002:14.8.47.3 GR22a: the end-of-page condition
*> occurs when the lines written do not fit within the page body, and the record is then presented on the first line
*> of the next logical page, so LINAGE-COUNTER is one again, GR7 c) 4.):
*>   WRITE 1, AFTER 1 LINE on a 5-line page body: line 2 fits, so the NOT AT END-OF-PAGE imperative runs
*>     (GR24) and the AT END-OF-PAGE one does not. LINAGE-COUNTER 2, I-O status 00.
*>   WRITE 2, AFTER 9 LINES: line 11 does not fit, so the AT EOP imperative runs and NOT AT EOP is ignored (GR23 b),
*>     written after it (any order, §2002:F.2 item 33). LINAGE-COUNTER 1, I-O status 00. RETRY and WITH NO LOCK
*>     follow the phrases, as printed.
*>   WRITE 3, FILE LPF FROM W-LINE (the FILE phrase, §2002:14.8.47.1) with no ADVANCING: line 2 fits; only an AT EOP
*>     phrase is written, so nothing is displayed. LINAGE-COUNTER 2, I-O status 00. RETRY FOR 1 SECONDS follows it.
*>   Each WRITE is unshared (OPEN OUTPUT, one connector), so no retry and no lock contention arises.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5620A.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT LPF ASSIGN TO "pb5620a.prt" ORGANIZATION SEQUENTIAL
        LOCK MODE IS MANUAL
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD LPF LINAGE IS 5 LINES.
01 P-REC PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 LC PIC 99.
01 W-LINE PIC X(4) VALUE "CCCC".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT LPF
    MOVE "AAAA" TO P-REC
    WRITE P-REC AFTER ADVANCING 1 LINE
        AT END-OF-PAGE DISPLAY "1 AT END-OF-PAGE"
        NOT AT END-OF-PAGE DISPLAY "1 NOT AT END-OF-PAGE"
        WITH LOCK
    END-WRITE
    MOVE LINAGE-COUNTER TO LC
    DISPLAY "1 FS=" FS " LC=" LC
    MOVE "BBBB" TO P-REC
    WRITE P-REC AFTER ADVANCING 9 LINES
        NOT AT EOP DISPLAY "2 NOT AT EOP"
        AT EOP DISPLAY "2 AT EOP"
        RETRY 2 TIMES
        WITH NO LOCK
    END-WRITE
    MOVE LINAGE-COUNTER TO LC
    DISPLAY "2 FS=" FS " LC=" LC
    WRITE FILE LPF FROM W-LINE
        AT EOP DISPLAY "3 AT EOP"
        RETRY FOR 1 SECONDS
    END-WRITE
    MOVE LINAGE-COUNTER TO LC
    DISPLAY "3 FS=" FS " LC=" LC
    CLOSE LPF
    GOBACK.
END PROGRAM PB5620A.
*>--- test
*> id: pb5579_write_file_indexed_relative_2002
*> rules: [2002-SR-14.8.47.2-3, 2002-GR-14.8.47.3-5]
*> accept: [2002]
*> portable: unverified
*>---
*> kb/Work PB5579 - (the 2002 twin of pb5579_write_file_indexed_relative: one program, the 2002 rules it witnesses) - WRITE FILE file-name-1 FROM ... on an INDEXED and a RELATIVE file, the printed Format 2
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
PROGRAM-ID. PB5579V2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FI ASSIGN TO "pb5579wi2.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC RECORD KEY IS KEY1
        FILE STATUS IS FS.
    SELECT FR ASSIGN TO "pb5579wr2.dat" ORGANIZATION IS RELATIVE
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
END PROGRAM PB5579V2.
*>--- test
*> id: pb5620-write-lock-after-invalid-key
*> rules: [2002-SR-14.8.47.2-3, SR-14.9.51.3-3]
*> portable: unverified
*>---
*> kb/Work PB5620 - §2002:14.8.47.2 SR3 "If the organization of the write file is indexed or relative, format 2 shall be
*> specified." (§2023:14.9.51.3 SR3), and every edition's Format 2 prints [ retry-phrase ] and WITH LOCK / WITH NO LOCK
*> BEFORE the INVALID KEY phrases (§2002:14.8.47.1, §2023:14.9.51.2); only the 2002 Format 1 prints the pair after a
*> conditional phrase, and that phrase is END-OF-PAGE. §2023:5.2.1: "The words, phrases, clauses, punctuation, and
*> operands in each general format shall be written in the compilation group in the sequence given in the general
*> format, unless otherwise specified by the rules of that format." Refused at every edition that has the phrases.
*> Expected: COBOL2987.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5620N3.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb5620n3.dat" ORGANIZATION INDEXED
        ACCESS MODE RANDOM RECORD KEY IS IX-KEY
        LOCK MODE IS MANUAL.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT IXF
    MOVE "AAAA" TO IX-KEY
    WRITE IX-REC
        INVALID KEY DISPLAY "INVALID"
        WITH LOCK
    END-WRITE
    CLOSE IXF
    STOP RUN.
*>--- test
*> id: pb5579_write_file_sequential_2002
*> rules: [2002-SR-14.8.47.2-7, 2002-SR-14.8.47.2-10, 2002-GR-14.8.47.3-5]
*> accept: [2002]
*> portable: unverified
*>---
*> kb/Work PB5579 - (the 2002 twin of pb5579_write_file_sequential: one program, the 2002 rules it witnesses) - WRITE FILE file-name-1 FROM { identifier-1 | literal-1 }, the FILE alternative of the WRITE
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
PROGRAM-ID. PB5579W2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb5579ws2.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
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
END PROGRAM PB5579W2.
