      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5076-rewrite-without-invalid-key-85
      *> rules: [GR-14.9.35.4-19]
      *> portable: unverified
      *>---
      *> kb/Work PB5076 - 1985:IX.4.6.3 SR3: "The INVALID KEY phrase must be specified in the REWRITE statement for indexed files for which
      *>   an appropriate USE AFTER STANDARD EXCEPTION procedure is not specified." (cite.py: OK, as amended by X3.23a-1989).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5076N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB5076N4.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XK.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XREC.
           05  XK  PIC X(2).
           05  XD  PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O XF.
           MOVE "AAAA" TO XREC.
           REWRITE XREC.
           CLOSE XF.
           STOP RUN.
      *>--- test
      *> id: l1c26_rewrite_relative_invalid_key
      *> rules: [GR-14.9.35.4-19, GR-14.9.35.4-20, GR-14.9.35.4-21, 1985-GR-VIII.4.6.4-10, 1985-GR-VIII.4.6.4-12, 1985-GR-IX.4.6.4-10, 1985-GR-IX.4.6.4-12]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.35.4 GR19 GR20 GR21 — relative REWRITE: key, size
      *> GR19: "Transfer of control following the successful or
      *>   unsuccessful execution of the REWRITE operation depends on
      *>   the presence or absence of the optional INVALID KEY and NOT
      *>   INVALID KEY phrases in the REWRITE statement. (See 9.1.14,
      *>   Invalid key condition.)"
      *> GR20: "The number of bytes in ... the record referenced by
      *>   record-name-1 ... shall not be larger than the largest or
      *>   smaller than the smallest number of bytes allowed by the
      *>   RECORD IS VARYING clause ... If this rule is violated, the
      *>   execution of the REWRITE statement is unsuccessful and the
      *>   I-O status in the rewrite file connector is set to '44'."
      *> GR21: "For a file accessed in either random or dynamic access
      *>   mode, the operating environment logically replaces the
      *>   record identified by the relative key data item ... If the
      *>   file does not contain the record specified by the key, the
      *>   invalid key condition exists. ... the I-O status in the
      *>   rewrite file connector is set to the invalid key condition
      *>   '23'."
      *> cite.py --check:
      *>   OK  §2023:14.9.35.4 GR19  (General rules)
      *>   OK  §2023:14.9.35.4 GR20  (General rules)
      *>   OK  §2023:14.9.35.4 GR21  (General rules)
      *>   OK  §2023:14.9.35.4 GR14  (General rules)  unsuccessful: "no
      *>       logical record updating takes place, the content of the
      *>       record area is unaffected"
      *>   OK  §2023:9.1.14 2)  "If the INVALID KEY phrase is specified ...
      *>       any applicable exception processing statements are not
      *>       executed, and control is transferred to the
      *>       imperative-statement specified in the INVALID KEY phrase"
      *>   OK  §2023:9.1.14 3)  "If the INVALID KEY phrase is not specified
      *>       ... any applicable exception processing statements are
      *>       executed"
      *>   OK  §2023:9.1.14 4)  "the INVALID KEY phrase is ignored, if
      *>       specified" -- cite.py labels this "4)" but it is the
      *>       UNNUMBERED paragraph following that list (PB1554)
      *>   OK  §2023:9.1.14 1)  (second list) "If the I-O status indicates
      *>       an unsuccessful completion that is not an invalid key
      *>       condition, control is transferred according to the rules
      *>       of any applicable exception processing statements"
      *>   OK  §2023:9.1.14 2)  (second list) "control is transferred to the
      *>       end of the input-output statement or to the
      *>       imperative-statement specified in the NOT INVALID KEY
      *>       phrase if it is specified"
      *>   OK  §2023:14.9.49.4 GR6  format 1 USE procedures "are executed ...
      *>       upon the unsuccessful execution of an input-output
      *>       operation unless an AT END or INVALID KEY phrase takes
      *>       precedence"
      *>   OK  §2023:13.18.43.4 GR13a  REWRITE record size = content of
      *>       data-name-1 (the DEPENDING ON item LN)
      *>   OK  §2023:13.18.43.4 GR15  after a successful READ data-name-1
      *>       holds the size of the record just read
      *> Setup: slot 1 = 'AAAAAAAAAA' (10), slot 2 = 'BBBBBBBBBB' (10);
      *> slots 7 and 9 are empty. VARYING 5 TO 20. DECL counts USE runs.
      *> Derivation of every expected line:
      *>  C1 RK=7 (empty), both phrases: GR21 -> invalid key, '23';
      *>     9.1.14 2) -> INVALID arm, declarative NOT run;
      *>     §2023:14.9.35.4 GR14 -> record area unaffected:
      *>     "C1 ST=23 DECL=0 REC=XXXXXXXXXX ARM=INVALID"
      *>  C2 RK=1 (present), LN=12, both phrases: GR21 -> slot 1
      *>     replaced, '00'; 9.1.14 (second list) 2) -> NOT INVALID arm:
      *>     "C2 ST=00 DECL=0 ARM=NOT-INVALID"
      *>  C2R READ slot 1: the new 12-byte record (GR21 + 13.18.43 15):
      *>     "C2R ST=00 LN=  12 REC=CCCCCCCCCCCC"
      *>  C2S READ slot 2: untouched (GR21 replaced slot 1, not 2):
      *>     "C2S ST=00 LN=  10 REC=BBBBBBBBBB"
      *>  C3 RK=9 (empty), only NOT INVALID KEY: invalid key '23';
      *>     9.1.14 3) -> USE procedure runs (DECL 0->1); NOT arm not
      *>     taken (not a successful completion):
      *>     "C3 ST=23 DECL=1 ARM=NONE"
      *>  C4 RK=2 (present), only INVALID KEY: success '00'; the
      *>     INVALID KEY phrase is ignored; no NOT phrase -> end of
      *>     statement; no USE run:
      *>     "C4 ST=00 DECL=1 ARM=NONE"
      *>  C5 RK=1, LN=3 (< 5), both phrases: GR20 -> '44'; not an
      *>     invalid key -> neither arm; 9.1.14 (second list) 1) and
      *>     14.9.49 GR6 -> USE runs (DECL 1->2); GR14 area unaffected:
      *>     "C5 ST=44 DECL=2 REC=ZZZ ARM=NONE"
      *>  C6 RK=1, LN=21 (> 20; RELF-REC is 20 bytes per 13.18.43 SR4;
      *>     LN alone sets the size, GR13 a)), both phrases: as C5,
      *>     DECL 2->3:
      *>     "C6 ST=44 DECL=3 ARM=NONE"
      *>  C6R READ slot 1: C5/C6 did not update it (GR14):
      *>     "C6R ST=00 LN=  12 REC=CCCCCCCCCCCC"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C26A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "L1C26A.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON LN.
       01  RELF-REC                  PIC X(20).
       WORKING-STORAGE SECTION.
       01  RK                      PIC 9(4).
       01  LN                      PIC 9(4).
       01  ST                      PIC XX.
       01  DECL-CNT                PIC 9 VALUE 0.
       01  ARM                     PIC X(11).
       01  DECL-CNT-E PIC X.
       01  LN-E PIC ZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RELF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RELF.
       RELF-ERR-P.
           ADD 1 TO DECL-CNT.
       END DECLARATIVES.
       MAIN-S SECTION.
       M-1.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE 10 TO LN
           MOVE "AAAAAAAAAA" TO RELF-REC
           WRITE RELF-REC
           MOVE 2 TO RK
           MOVE 10 TO LN
           MOVE "BBBBBBBBBB" TO RELF-REC
           WRITE RELF-REC
           CLOSE RELF
           OPEN I-O RELF
      *> C1: absent slot, both phrases
           MOVE "NONE" TO ARM
           MOVE 7 TO RK
           MOVE 10 TO LN
           MOVE "XXXXXXXXXX" TO RELF-REC
           REWRITE RELF-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           MOVE DECL-CNT TO DECL-CNT-E
           DISPLAY "C1 ST=" ST " DECL=" DECL-CNT-E
               " REC=" RELF-REC(1:10) " ARM=" ARM
      *> C2: present slot, both phrases
           MOVE "NONE" TO ARM
           MOVE 1 TO RK
           MOVE 12 TO LN
           MOVE "CCCCCCCCCCCC" TO RELF-REC
           REWRITE RELF-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           MOVE DECL-CNT TO DECL-CNT-E
           DISPLAY "C2 ST=" ST " DECL=" DECL-CNT-E " ARM=" ARM
           MOVE SPACES TO RELF-REC
           MOVE 1 TO RK
           READ RELF
           MOVE LN TO LN-E
           DISPLAY "C2R ST=" ST " LN=" LN-E " REC=" RELF-REC(1:LN)
           MOVE SPACES TO RELF-REC
           MOVE 2 TO RK
           READ RELF
           MOVE LN TO LN-E
           DISPLAY "C2S ST=" ST " LN=" LN-E " REC=" RELF-REC(1:LN)
      *> C3: absent slot, NOT INVALID KEY only
           MOVE "NONE" TO ARM
           MOVE 9 TO RK
           MOVE 10 TO LN
           MOVE "YYYYYYYYYY" TO RELF-REC
           REWRITE RELF-REC
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           MOVE DECL-CNT TO DECL-CNT-E
           DISPLAY "C3 ST=" ST " DECL=" DECL-CNT-E " ARM=" ARM
      *> C4: present slot, INVALID KEY only
           MOVE "NONE" TO ARM
           MOVE 2 TO RK
           MOVE 10 TO LN
           MOVE "DDDDDDDDDD" TO RELF-REC
           REWRITE RELF-REC
               INVALID KEY MOVE "INVALID" TO ARM
           END-REWRITE
           MOVE DECL-CNT TO DECL-CNT-E
           DISPLAY "C4 ST=" ST " DECL=" DECL-CNT-E " ARM=" ARM
      *> C5: record size below the VARYING minimum
           MOVE "NONE" TO ARM
           MOVE 1 TO RK
           MOVE 3 TO LN
           MOVE "ZZZ" TO RELF-REC
           REWRITE RELF-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           MOVE DECL-CNT TO DECL-CNT-E
           DISPLAY "C5 ST=" ST " DECL=" DECL-CNT-E
               " REC=" RELF-REC(1:3) " ARM=" ARM
      *> C6: record size above the VARYING maximum
           MOVE "NONE" TO ARM
           MOVE 1 TO RK
           MOVE 21 TO LN
           MOVE ALL "W" TO RELF-REC
           REWRITE RELF-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           MOVE DECL-CNT TO DECL-CNT-E
           DISPLAY "C6 ST=" ST " DECL=" DECL-CNT-E " ARM=" ARM
           MOVE SPACES TO RELF-REC
           MOVE 1 TO RK
           READ RELF
           MOVE LN TO LN-E
           DISPLAY "C6R ST=" ST " LN=" LN-E " REC=" RELF-REC(1:LN)
           CLOSE RELF
           EXIT PROGRAM.
       END PROGRAM L1C26A.
      *>--- test
      *> id: l1c26_rewrite_indexed_prime_key
      *> rules: [GR-14.9.35.4-22, GR-14.9.35.4-23, 1985-GR-IX.4.6.4-14]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.35.4 GR22 GR23 — indexed REWRITE by prime key
      *> GR22: "If the access mode of the REWRITE file connector is
      *>   sequential, the record to be replaced is specified by the
      *>   value of the prime record key. When the REWRITE statement is
      *>   executed the value of the prime record key of the record to
      *>   be replaced shall be equal to the value of the prime record
      *>   key of the last record read using this file connector. If it
      *>   is not, the execution of the REWRITE statement is
      *>   unsuccessful and the I-O status in the rewrite file
      *>   connector is set to the invalid key condition, '21'."
      *> GR23: "If the access mode of the rewrite file connector is
      *>   random or dynamic, the record to be replaced is specified by
      *>   the prime record key. If there is no existing record in the
      *>   physical file with that prime record key, the execution of
      *>   the REWRITE statement is unsuccessful and the I-O status in
      *>   the rewrite file connector is set to the invalid key
      *>   condition, '23'."
      *> cite.py --check:
      *>   OK  §2023:14.9.35.4 GR22  (General rules)
      *>   OK  §2023:14.9.35.4 GR23  (General rules)
      *>   OK  §2023:14.9.35.4 GR14  (General rules)  unsuccessful: "no
      *>       logical record updating takes place, the content of the
      *>       record area is unaffected"
      *>   OK  §2023:14.9.35.4 GR13  "The file position indicator in the
      *>       rewrite file connector is not affected"
      *>   OK  §2023:14.9.35.4 GR5  sequential access: the previous I-O
      *>       statement shall be a successful READ (else '43') -- both
      *>       sequential REWRITEs below directly follow a successful
      *>       READ, so '21' is the only possible failure
      *>   OK  §2023:14.9.35.3 SR2  INVALID KEY is forbidden only for
      *>       sequential organization and relative sequential access,
      *>       so it is legal on this indexed sequential file
      *>   OK  §2023:9.1.14 2)  INVALID KEY phrase -> its imperative runs
      *>   OK  §2023:9.1.14 2)  (second list) success -> NOT INVALID KEY
      *> Setup: XS (ACCESS SEQUENTIAL) holds K001A01V01, K002A02V02;
      *>        XD (ACCESS DYNAMIC)    holds K001B01V01, K002B02V02.
      *> Derivation of every expected line:
      *>  S1 READ XS -> K001; key changed to K002: GR22 -> '21', INVALID
      *>     arm; GR14 -> record area still K002NEWVAL:
      *>     "S1 ST=21 REC=K002NEWVAL ARM=INVALID"
      *>  S2 READ XS: GR13 -> position unchanged, next is K002, and GR14
      *>     -> K002 was not overwritten by S1:
      *>     "S2 ST=00 REC=K002A02V02"
      *>  S3 key equals last read (K002): GR22 satisfied -> '00', NOT
      *>     INVALID arm:
      *>     "S3 ST=00 ARM=NOT-INVALID"
      *>  S4/S5 reopen INPUT, read both: K001 intact, K002 replaced:
      *>     "S4 ST=00 REC=K001A01V01"
      *>     "S5 ST=00 REC=K002UPD002"
      *>  D1 XD, prime key K009 absent: GR23 -> '23', INVALID arm, GR14
      *>     record area unaffected:
      *>     "D1 ST=23 REC=K009NEWK09 ARM=INVALID"
      *>  D2 READ K001, then REWRITE with prime key K002: GR23 -> the
      *>     record replaced is the one with THAT prime key (K002), not
      *>     the last one read; '00', NOT INVALID arm:
      *>     "D2 ST=00 ARM=NOT-INVALID"
      *>  D3 READ K002 -> replaced; D4 READ K001 -> untouched:
      *>     "D3 ST=00 REC=K002NEWK02"
      *>     "D4 ST=00 REC=K001B01V01"
      *>  D5 reopen I-O, REWRITE K001 with no preceding READ: GR23
      *>     needs only an existing prime key (GR5 is sequential-only):
      *>     "D5 ST=00 ARM=NOT-INVALID"
      *>  D6 READ K001 -> "D6 ST=00 REC=K001NEWK01"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C26B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XS ASSIGN TO "L1C26BS.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XS-KEY
               FILE STATUS IS ST.
           SELECT XD ASSIGN TO "L1C26BD.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XD-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  XS.
       01  XS-REC.
           05  XS-KEY              PIC X(4).
           05  XS-DATA             PIC X(6).
       FD  XD.
       01  XD-REC.
           05  XD-KEY              PIC X(4).
           05  XD-DATA             PIC X(6).
       WORKING-STORAGE SECTION.
       01  ST                      PIC XX.
       01  ARM                     PIC X(11).
       PROCEDURE DIVISION.
       M-1.
           OPEN OUTPUT XS
           MOVE "K001A01V01" TO XS-REC
           WRITE XS-REC INVALID KEY CONTINUE END-WRITE
           MOVE "K002A02V02" TO XS-REC
           WRITE XS-REC INVALID KEY CONTINUE END-WRITE
           CLOSE XS
           OPEN I-O XS
           READ XS AT END CONTINUE END-READ
      *> S1: prime key differs from the last record read
           MOVE "NONE" TO ARM
           MOVE "K002" TO XS-KEY
           MOVE "NEWVAL" TO XS-DATA
           REWRITE XS-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           DISPLAY "S1 ST=" ST " REC=" XS-REC " ARM=" ARM
           READ XS AT END CONTINUE END-READ
           DISPLAY "S2 ST=" ST " REC=" XS-REC
      *> S3: prime key equals the last record read
           MOVE "NONE" TO ARM
           MOVE "UPD002" TO XS-DATA
           REWRITE XS-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           DISPLAY "S3 ST=" ST " ARM=" ARM
           CLOSE XS
           OPEN INPUT XS
           READ XS AT END CONTINUE END-READ
           DISPLAY "S4 ST=" ST " REC=" XS-REC
           READ XS AT END CONTINUE END-READ
           DISPLAY "S5 ST=" ST " REC=" XS-REC
           CLOSE XS
           OPEN OUTPUT XD
           MOVE "K001B01V01" TO XD-REC
           WRITE XD-REC INVALID KEY CONTINUE END-WRITE
           MOVE "K002B02V02" TO XD-REC
           WRITE XD-REC INVALID KEY CONTINUE END-WRITE
           CLOSE XD
           OPEN I-O XD
      *> D1: no record with this prime key
           MOVE "NONE" TO ARM
           MOVE "K009NEWK09" TO XD-REC
           REWRITE XD-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           DISPLAY "D1 ST=" ST " REC=" XD-REC " ARM=" ARM
      *> D2: replace by prime key, not by the last record read
           MOVE "K001" TO XD-KEY
           READ XD INVALID KEY CONTINUE END-READ
           MOVE "NONE" TO ARM
           MOVE "K002NEWK02" TO XD-REC
           REWRITE XD-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           DISPLAY "D2 ST=" ST " ARM=" ARM
           MOVE "K002" TO XD-KEY
           READ XD INVALID KEY CONTINUE END-READ
           DISPLAY "D3 ST=" ST " REC=" XD-REC
           MOVE "K001" TO XD-KEY
           READ XD INVALID KEY CONTINUE END-READ
           DISPLAY "D4 ST=" ST " REC=" XD-REC
           CLOSE XD
      *> D5: no preceding READ is required outside sequential access
           OPEN I-O XD
           MOVE "NONE" TO ARM
           MOVE "K001NEWK01" TO XD-REC
           REWRITE XD-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           DISPLAY "D5 ST=" ST " ARM=" ARM
           MOVE "K001" TO XD-KEY
           READ XD INVALID KEY CONTINUE END-READ
           DISPLAY "D6 ST=" ST " REC=" XD-REC
           CLOSE XD
           EXIT PROGRAM.
       END PROGRAM L1C26B.
      *>--- test
      *> id: pb5077-rewrite-from-own-record-area
      *> rules: [GR-14.9.35.4-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5077 - 1985:VII.4.5.3 SR1: "Record-name-1 and identifier-1 must not reference the same storage area." (cite.py: OK);
      *>   2002:14.8.33.2 SR1 says the same with "shall".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5077N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5077N3.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O SF.
           READ SF AT END DISPLAY "E".
           REWRITE SREC FROM SREC.
           CLOSE SF.
           STOP RUN.
      *>--- test
      *> id: pb5412-rewrite-from-record-area-refmod
      *> rules: [GR-14.9.35.4-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5412 - 1985:VII.4.5.3 SR1: "Record-name-1 and identifier-1
      *>   must not reference the same storage area." R1 (1:10) of the
      *>   10-character record R1 is that storage under another name
      *>   (cite.py: OK); refused COBOL6827 at 85 and 2002 like REWRITE
      *>   R1 FROM R1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5412N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5412N1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN I-O F1.
           READ F1 AT END CONTINUE END-READ.
           REWRITE R1 FROM R1 (1:10).
           CLOSE F1.
           STOP RUN.
      *>--- test
      *> id: pb5579-rewrite-file-figurative-literal
      *> rules: [SR-14.9.35.3-10, 2002-SR-14.8.33.2-10]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.33.2 SR10b "literal-1 shall be an alphanumeric, boolean, or national literal and shall
      *> not be a figurative constant": ALL "AB" and a numeric literal are refused. Expected: COBOL7352.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N06.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F.
           REWRITE FILE F FROM ALL "AB".
           REWRITE FILE F FROM 7.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5579-rewrite-file-no-from
      *> rules: [SR-14.9.35.3-10, 2002-SR-14.8.33.2-10]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.33.2 SR10 "If the FILE phrase is specified, the FROM phrase shall also be specified"
      *> (§2023:14.9.35.3 SR10). Expected: COBOL7351.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N04.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F.
           REWRITE FILE F.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5579-rewrite-file-report-file
      *> rules: [SR-14.9.35.3-11, 2002-SR-14.8.33.2-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.33.2 SR11 "File-name-1 shall not reference a report file or a sort-merge file description
      *> entry" (§2023:14.9.35.3 SR11): REWRITE FILE names a report file. Expected: COBOL2577.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579R02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579R02.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT RPF ASSIGN TO "r.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       FD RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       REPORT SECTION.
       RD RPT.
       01 LN TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           REWRITE FILE RPF FROM W10.
           STOP RUN.
      *>--- test
      *> id: pb5579-rewrite-file-sort-merge-file
      *> rules: [SR-14.9.35.3-11, 2002-SR-14.8.33.2-11, SR-13.4.6.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.33.2 SR11 "File-name-1 shall not reference a report file or a sort-merge file description
      *> entry": REWRITE FILE S is refused. Expected: COBOL1692.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N14.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT S ASSIGN TO "P5579N14s.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       SD S.
       01 RS PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN.
           REWRITE FILE S FROM W10.
           STOP RUN.
      *>--- test
      *> id: pb5579-rewrite-file-object-reference
      *> rules: [SR-14.9.35.3-12, 2002-SR-14.8.33.2-12]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.33.2 SR12 "the description of identifier-1, including its subordinate data items, shall
      *> not contain a data item described with a USAGE OBJECT REFERENCE clause". Expected: COBOL7352.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N12.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F.
           REWRITE FILE F FROM OBJ.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: rewrite-invalid-key-relative-sequential
      *> rules: [SR-14.9.35.3-2, 2002-SR-14.8.33.2-3]
      *> portable: unverified
      *>---
      *> ISO 14.9.35.3 SR2 SECOND ARM: "... or a file with relative
      *> organization and sequential access mode." The twin of
      *> rewrite-invalid-key-sequential-org -- both arms of ONE rule, so
      *> both are pinned (kb/Work PB144).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB144N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "n3.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS R-K.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 R-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 R-K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O R
           READ R
           REWRITE R-REC
               INVALID KEY CONTINUE
           END-REWRITE
           STOP RUN.
      *>--- test
      *> id: rewrite-invalid-key-sequential-org
      *> rules: [SR-14.9.35.3-2, 2002-SR-14.8.33.2-3]
      *> portable: unverified
      *>---
      *> ISO 14.9.35.3 SR2 FIRST ARM: "Neither the INVALID KEY phrase nor
      *> the NOT INVALID KEY phrase shall be specified for a REWRITE
      *> statement that references a file with SEQUENTIAL ORGANIZATION or
      *> a file with relative organization and sequential access mode."
      *> This arm bound through SequentialIoBinder.BindRewrite, which did
      *> not read the phrase AT ALL -- parsed and dropped, no diagnostic.
      *> Its relative twin is rewrite-invalid-key-relative-sequential; a
      *> fix landing only one of them repeats the two-arm defect shape
      *> that made this rule wrong in the first place (kb/Work PB144).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB144N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "n2.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O S
           READ S
           REWRITE S-REC
               INVALID KEY CONTINUE
           END-REWRITE
           STOP RUN.
