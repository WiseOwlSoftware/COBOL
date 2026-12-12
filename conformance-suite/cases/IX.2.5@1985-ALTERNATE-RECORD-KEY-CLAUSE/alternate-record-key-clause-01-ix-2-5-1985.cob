      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_2_5_2
      *> rules: [1985-FMT-IX.2.5.2]
      *> accept: [85]
      *>---
      *> §1985:IX.2.5.2 (THE ALTERNATE RECORD KEY CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ALTKEY.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IXF ASSIGN TO IXFILE
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS DYNAMIC
000900         RECORD KEY IS IX-KEY
001000         ALTERNATE RECORD KEY IS IX-ALT WITH DUPLICATES.
001100 DATA DIVISION.
001200 FILE SECTION.
001300 FD  IXF.
001400 01  IX-REC.
001500     05 IX-KEY PIC X(3).
001600     05 IX-ALT PIC X(1).
001700 PROCEDURE DIVISION.
001800 P1.
001900     OPEN OUTPUT IXF.
002000     MOVE "001" TO IX-KEY. MOVE "A" TO IX-ALT.
002100     WRITE IX-REC INVALID KEY DISPLAY "W1 ERR".
002200     MOVE "002" TO IX-KEY. MOVE "A" TO IX-ALT.
002300     WRITE IX-REC INVALID KEY DISPLAY "W2 ERR".
002400     MOVE "003" TO IX-KEY. MOVE "B" TO IX-ALT.
002500     WRITE IX-REC INVALID KEY DISPLAY "W3 ERR".
002600     CLOSE IXF.
002700     OPEN INPUT IXF.
002800     MOVE "A" TO IX-ALT.
002900     START IXF KEY IS EQUAL TO IX-ALT
003000         INVALID KEY DISPLAY "START ERR".
003100     READ IXF NEXT RECORD AT END DISPLAY "EOF".
003200     DISPLAY IX-KEY.
003300     READ IXF NEXT RECORD AT END DISPLAY "EOF".
003400     DISPLAY IX-KEY.
003500     CLOSE IXF.
003600     EXIT PROGRAM.
       END PROGRAM ALTKEY.
      *>--- test
      *> id: g85_bf29_04
      *> rules: [1985-GR-IX.2.5.4-1]
      *> accept: [85]
      *>---
      * §1985:IX.2.5.4 GR1 - "An ALTERNATE RECORD KEY clause specifies an
      * alternate record key for the file with which this clause is
      * associated." R-ALT is declared as an alternate key, so it is a key
      * of the file: a random READ ... KEY IS R-ALT finds a record by it
      * (K1, §1985:IX.4.5.4 GR15, GR17), a value no record holds is the
      * invalid key 23 (K2), and START ... KEY on it followed by READ NEXT
      * walks the file in alternate-key order (W1-W5). The prime and
      * alternate orders are exact opposites (prime 01..04, alternate
      * AA=04 .. DD=01), so a walk that ignored the alternate key would
      * print 01 first instead of 04.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2904.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85bf2904.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-ALT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 R-KEY PIC X(2).
           05 R-ALT PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  N  PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "01DD" TO R.
           WRITE R INVALID KEY
           DISPLAY "W01 INVALID " FS.
           MOVE "02CC" TO R.
           WRITE R INVALID KEY
           DISPLAY "W02 INVALID " FS.
           MOVE "03BB" TO R.
           WRITE R INVALID KEY
           DISPLAY "W03 INVALID " FS.
           MOVE "04AA" TO R.
           WRITE R INVALID KEY
           DISPLAY "W04 INVALID " FS.
           CLOSE F.
           OPEN INPUT F.
           MOVE "BB" TO R-ALT.
           READ F KEY IS R-ALT INVALID KEY
           DISPLAY "K1 INVALID " FS
               NOT INVALID KEY
               DISPLAY "K1 " FS " " R.
           MOVE "ZZ" TO R-ALT.
           READ F KEY IS R-ALT INVALID KEY
           DISPLAY "K2 INVALID " FS
               NOT INVALID KEY
               DISPLAY "K2 " FS " " R.
           MOVE "AA" TO R-ALT.
           START F KEY IS EQUAL TO R-ALT
               INVALID KEY
               DISPLAY "ST INVALID " FS.
           PERFORM WALK-ONE VARYING N FROM 1 BY 1 UNTIL N > 5.
           CLOSE F.
           EXIT PROGRAM.
       WALK-ONE.
           READ F NEXT AT END
           MOVE N TO N-E
           DISPLAY "W" N-E " AT END " FS
               NOT AT END
               MOVE N TO N-E
               DISPLAY "W" N-E " " FS " " R.
       END PROGRAM G85BF2904.
      *>--- test
      *> id: g85_bf25_06
      *> rules: [1985-GR-IX.2.5.4-2]
      *> accept: [85]
      *> portable: unverified
      *> main: yes
      *>---
      *> §1985:IX.2.5.4 GR2 - the alternate record keys presented when
      *> an indexed file is opened are those it was created with.
      *  GR2: "The data description of data-name-1 as well as its
      *  relative location within a record must be the same as that
      *  used when the file was created. The number of alternate
      *  record keys for the file must also be the same as that used
      *  when the file was created." §1985:IX.4.4.4 GR8: a file
      *  attribute conflict makes the OPEN unsuccessful, and "The
      *  implementor defines which of the fixed file attributes are
      *  validated"; WiseOwl COBOL validates the key count and each
      *  key's position and length (docs/conformance/7/DOC-A.1-129.md),
      *  so a difference is status 39 (§1985:IX.1.3.4).
      *  IX-MAKE creates the file: prime key X(4) at positions 1-4,
      *  one alternate key X(3) WITH DUPLICATES at positions 5-7.
      *  S1  Write three records, two sharing alternate value RED.
      *  S2  IX-SAME (other names, the same two keys): OPEN 00. A
      *      READ by the alternate key GRN finds K002; a READ by RED
      *      finds the first RED record written, K001
      *      (§1985:IX.4.5.4 GR17), with status 02 because the next
      *      record by that key, K003, has the same value
      *      (§1985:IX.1.3.4).
      *  S3  IX-MOVED has the alternate X(3) at positions 6-8: 39.
      *  S4  IX-NOALT declares no alternate key (count 0): 39.
      *  S5  IX-TWO declares two alternate keys (count 2): 39.
      *  S6  IX-MAKE still opens 00 and reads K003 by its prime key.
      *  A leg fails if a matching description is refused, a READ by
      *  the alternate key misses, or a moved key or a different key
      *  count is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2506.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-MAKE ASSIGN TO "g85bf2506.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS MK-KEY
               ALTERNATE RECORD KEY IS MK-ALT WITH DUPLICATES
               FILE STATUS IS MK-ST.
           SELECT IX-SAME ASSIGN TO "g85bf2506.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS SM-KEY
               ALTERNATE RECORD KEY IS SM-ALT WITH DUPLICATES
               FILE STATUS IS SM-ST.
           SELECT IX-MOVED ASSIGN TO "g85bf2506.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS MV-KEY
               ALTERNATE RECORD KEY IS MV-ALT WITH DUPLICATES
               FILE STATUS IS MV-ST.
           SELECT IX-NOALT ASSIGN TO "g85bf2506.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS NA-KEY
               FILE STATUS IS NA-ST.
           SELECT IX-TWO ASSIGN TO "g85bf2506.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS TW-KEY
               ALTERNATE RECORD KEY IS TW-ALT WITH DUPLICATES
               ALTERNATE RECORD KEY IS TW-ALT2 WITH DUPLICATES
               FILE STATUS IS TW-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-MAKE.
       01  MK-REC.
           05 MK-KEY  PIC X(4).
           05 MK-ALT  PIC X(3).
           05 MK-DATA PIC X(13).
       FD  IX-SAME.
       01  SM-REC.
           05 SM-KEY  PIC X(4).
           05 SM-ALT  PIC X(3).
           05 SM-REST PIC X(13).
       FD  IX-MOVED.
       01  MV-REC.
           05 MV-KEY  PIC X(4).
           05 MV-GAP  PIC X.
           05 MV-ALT  PIC X(3).
           05 MV-REST PIC X(12).
       FD  IX-NOALT.
       01  NA-REC.
           05 NA-KEY  PIC X(4).
           05 NA-REST PIC X(16).
       FD  IX-TWO.
       01  TW-REC.
           05 TW-KEY  PIC X(4).
           05 TW-ALT  PIC X(3).
           05 TW-ALT2 PIC X(3).
           05 TW-REST PIC X(10).
       WORKING-STORAGE SECTION.
       01  MK-ST PIC XX.
       01  SM-ST PIC XX.
       01  MV-ST PIC XX.
       01  NA-ST PIC XX.
       01  TW-ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IX-MAKE.
           MOVE "K001" TO MK-KEY.
           MOVE "RED" TO MK-ALT.
           MOVE "APPLE" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W1-INVALID".
           MOVE "K002" TO MK-KEY.
           MOVE "GRN" TO MK-ALT.
           MOVE "PEAR" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W2-INVALID".
           MOVE "K003" TO MK-KEY.
           MOVE "RED" TO MK-ALT.
           MOVE "CHERRY" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W3-INVALID".
           CLOSE IX-MAKE.
           DISPLAY "S1-MAKE=" MK-ST.
           OPEN INPUT IX-SAME.
           DISPLAY "S2-OPEN=" SM-ST.
           MOVE "GRN" TO SM-ALT.
           READ IX-SAME KEY IS SM-ALT
               INVALID KEY DISPLAY "S2-GRN-INVALID".
           DISPLAY "S2-GRN=" SM-ST " [" SM-REC "]".
           MOVE "RED" TO SM-ALT.
           READ IX-SAME KEY IS SM-ALT
               INVALID KEY DISPLAY "S2-RED-INVALID".
           DISPLAY "S2-RED=" SM-ST " [" SM-REC "]".
           CLOSE IX-SAME.
           OPEN INPUT IX-MOVED.
           DISPLAY "S3-MOVED=" MV-ST.
           IF MV-ST = "00"
               CLOSE IX-MOVED.
           OPEN INPUT IX-NOALT.
           DISPLAY "S4-NOALT=" NA-ST.
           IF NA-ST = "00"
               CLOSE IX-NOALT.
           OPEN INPUT IX-TWO.
           DISPLAY "S5-TWO=" TW-ST.
           IF TW-ST = "00"
               CLOSE IX-TWO.
           OPEN INPUT IX-MAKE.
           DISPLAY "S6-OPEN=" MK-ST.
           MOVE "K003" TO MK-KEY.
           READ IX-MAKE INVALID KEY DISPLAY "S6-INVALID".
           DISPLAY "S6-READ=" MK-ST " [" MK-REC "]".
           CLOSE IX-MAKE.
           STOP RUN.
      *>--- test
      *> id: g85_bf25_06-use-85
      *> rules: [1985-GR-IX.2.5.4-2]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.2.5.4 GR2: "The data description of data-name-1 as
      *> well as its relative location within a record must be the same
      *> as that used when the file was created." The file is created
      *> with a prime key and one alternate key; a second file-name
      *> that describes both keys the same way at the same places opens
      *> (00) and reads by the alternate key, a duplicated value giving
      *> the first record written (§1985:IX.4.5.4 GR17). What an OPEN
      *> does with a differing description is the implementor's to
      *> validate (§1985:IX.4.4.4 GR8, status 39), so the test pins no
      *> refusal. No status is critical.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688804.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-MAKE ASSIGN TO "g85bf2506.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS MK-KEY
               ALTERNATE RECORD KEY IS MK-ALT WITH DUPLICATES
               FILE STATUS IS MK-ST.
           SELECT IX-SAME ASSIGN TO "g85bf2506.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS SM-KEY
               ALTERNATE RECORD KEY IS SM-ALT WITH DUPLICATES
               FILE STATUS IS SM-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-MAKE.
       01  MK-REC.
           05 MK-KEY  PIC X(4).
           05 MK-ALT  PIC X(3).
           05 MK-DATA PIC X(13).
       FD  IX-SAME.
       01  SM-REC.
           05 SM-KEY  PIC X(4).
           05 SM-ALT  PIC X(3).
           05 SM-REST PIC X(13).
       WORKING-STORAGE SECTION.
       01  MK-ST PIC XX.
       01  SM-ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IX-MAKE.
           MOVE "K001" TO MK-KEY.
           MOVE "RED" TO MK-ALT.
           MOVE "APPLE" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W1-INVALID".
           MOVE "K002" TO MK-KEY.
           MOVE "GRN" TO MK-ALT.
           MOVE "PEAR" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W2-INVALID".
           MOVE "K003" TO MK-KEY.
           MOVE "RED" TO MK-ALT.
           MOVE "CHERRY" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W3-INVALID".
           CLOSE IX-MAKE.
           DISPLAY "S1-MAKE=" MK-ST.
           OPEN INPUT IX-SAME.
           DISPLAY "S2-OPEN=" SM-ST.
           MOVE "GRN" TO SM-ALT.
           READ IX-SAME KEY IS SM-ALT
               INVALID KEY DISPLAY "S2-GRN-INVALID".
           DISPLAY "S2-GRN=" SM-ST " [" SM-REC "]".
           MOVE "RED" TO SM-ALT.
           READ IX-SAME KEY IS SM-ALT
               INVALID KEY DISPLAY "S2-RED-INVALID".
           DISPLAY "S2-RED [" SM-REC "]".
           CLOSE IX-SAME.
           OPEN INPUT IX-MAKE.
           DISPLAY "S3-OPEN=" MK-ST.
           MOVE "K003" TO MK-KEY.
           READ IX-MAKE INVALID KEY DISPLAY "S3-INVALID".
           DISPLAY "S3-READ=" MK-ST " [" MK-REC "]".
           CLOSE IX-MAKE.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-IX_2_5_4-3
      *> rules: [1985-GR-IX.2.5.4-3]
      *> accept: [85]
      *>---
      *> §1985:IX.2.5.4 GR3 (THE ALTERNATE RECORD KEY CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTDUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PKEY
               ALTERNATE RECORD KEY IS AKEY WITH DUPLICATES
               ALTERNATE RECORD KEY IS UKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 PKEY PIC X(4).
           05 AKEY PIC X(4).
           05 UKEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  EOF-FLAG PIC X VALUE "N".
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "0001" TO PKEY.
           MOVE "AAAA" TO AKEY.
           MOVE "U001" TO UKEY.
           WRITE IREC
               INVALID KEY DISPLAY "WRITE 1 INVALID"
               NOT INVALID KEY DISPLAY "WRITE 1 OK"
           END-WRITE.
           MOVE "0002" TO PKEY.
           MOVE "AAAA" TO AKEY.
           MOVE "U002" TO UKEY.
           WRITE IREC
               INVALID KEY DISPLAY "WRITE 2 INVALID"
               NOT INVALID KEY DISPLAY "WRITE 2 OK"
           END-WRITE.
           MOVE "0003" TO PKEY.
           MOVE "BBBB" TO AKEY.
           MOVE "U001" TO UKEY.
           WRITE IREC
               INVALID KEY DISPLAY "WRITE 3 INVALID"
               NOT INVALID KEY DISPLAY "WRITE 3 OK"
           END-WRITE.
           CLOSE IFILE.
           OPEN INPUT IFILE.
           MOVE "AAAA" TO AKEY.
           START IFILE KEY IS EQUAL TO AKEY
               INVALID KEY MOVE "Y" TO EOF-FLAG
           END-START.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ IFILE NEXT RECORD
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       IF AKEY = "AAAA"
                           ADD 1 TO CNT
                       ELSE
                           MOVE "Y" TO EOF-FLAG
                       END-IF
               END-READ
           END-PERFORM.
           MOVE CNT TO CNT-E
           DISPLAY "COUNT " CNT-E.
           CLOSE IFILE.
           EXIT PROGRAM.
       END PROGRAM ALTDUP.
      *>--- test
      *> id: g85_f17_07
      *> rules: [1985-GR-IX.2.5.4-4]
      *> accept: [85]
      *>---
      *> §1985:IX.2.5.4 GR4 - data-name-1 need be described in only one
      *> record description; its character positions are implicitly
      *> keys for every other record description of the file. The
      *> alternate key ALT-A is described in REC-A only (positions 5-8);
      *> records are written through REC-A and through REC-B, whose
      *> positions 5-8 lie in B-DATA. Random READs by the alternate key
      *> find the REC-B records by the value placed in B-DATA(1:4). A
      *> compiler that keys only REC-A's writes reports 23 (INVALID).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1707.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85F17XK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS KEY-A
               ALTERNATE RECORD KEY IS ALT-A
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  REC-A.
           05  KEY-A PIC X(4).
           05  ALT-A PIC X(4).
           05  A-REST PIC X(4).
       01  REC-B.
           05  B-HEAD PIC X(4).
           05  B-DATA PIC X(8).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT XF.
           MOVE "K001" TO KEY-A.
           MOVE "AAAA" TO ALT-A.
           MOVE "RECA" TO A-REST.
           WRITE REC-A INVALID KEY DISPLAY "WRITE A FAILED".
           MOVE "K002" TO B-HEAD.
           MOVE "BBBBRECB" TO B-DATA.
           WRITE REC-B INVALID KEY DISPLAY "WRITE B FAILED".
           MOVE "K003" TO B-HEAD.
           MOVE "CCCCRECC" TO B-DATA.
           WRITE REC-B INVALID KEY DISPLAY "WRITE C FAILED".
           CLOSE XF.
           OPEN INPUT XF.
           MOVE "CCCC" TO ALT-A.
           READ XF KEY IS ALT-A INVALID KEY DISPLAY "INVALID CCCC".
           DISPLAY "ALT CCCC " ST " " REC-B.
           MOVE "BBBB" TO ALT-A.
           READ XF KEY IS ALT-A INVALID KEY DISPLAY "INVALID BBBB".
           DISPLAY "ALT BBBB " ST " " REC-B.
           MOVE "AAAA" TO ALT-A.
           READ XF KEY IS ALT-A INVALID KEY DISPLAY "INVALID AAAA".
           DISPLAY "ALT AAAA " ST " " REC-A.
           CLOSE XF.
           EXIT PROGRAM.
       END PROGRAM G85F1707.
      *>--- test
      *> id: 1985-SR-IX_2_5_3-1
      *> rules: [1985-SR-IX.2.5.3-1]
      *> accept: [85]
      *>---
      *> §1985:IX.2.5.3 SR1 (THE ALTERNATE RECORD KEY CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEYQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "ALTKEYQ"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PRIME-KEY
               ALTERNATE RECORD KEY IS ALT-KEY OF IDX-REC.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IDX-REC.
           05  PRIME-KEY  PIC X(4).
           05  ALT-KEY    PIC X(4).
           05  REC-DATA   PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  ALT-KEY    PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE.
           MOVE "0001" TO PRIME-KEY.
           MOVE "BBBB" TO ALT-KEY OF IDX-REC.
           MOVE "FIRST" TO REC-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IDX-FILE.
           OPEN INPUT IDX-FILE.
           MOVE SPACES TO REC-DATA.
           MOVE "BBBB" TO ALT-KEY OF IDX-REC.
           READ IDX-FILE KEY IS ALT-KEY OF IDX-REC
               INVALID KEY DISPLAY "READ FAILED".
           IF REC-DATA = "FIRST"
               DISPLAY "ALT KEY READ OK".
           CLOSE IDX-FILE.
           EXIT PROGRAM.
       END PROGRAM ALTKEYQ.
      *>--- test
      *> id: g85_bf21_08
      *> rules: [1985-SR-IX.2.5.3-1]
      *> accept: [85]
      *>---
      *> §1985:IX.2.5.3 SR1 - data-name-1 of the ALTERNATE RECORD KEY
      *> clause may be qualified. A-KEY and B-KEY are also declared in
      *> WORKING-STORAGE, so only the qualifiers (A-KEY OF A-GRP OF
      *> I-REC, two levels; B-KEY IN I-REC) name the record's items. The
      *> working-storage items hold other values, so a key bound to them
      *> (or a refused qualified name) changes the "ALT" lines: each
      *> keyed READ must find the record whose own positions match.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2108.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-F ASSIGN TO "BF2108.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS P-KEY
               ALTERNATE RECORD KEY IS A-KEY OF A-GRP OF I-REC
                   WITH DUPLICATES
               ALTERNATE RECORD KEY IS B-KEY IN I-REC.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-F.
       01  I-REC.
           05  P-KEY            PIC X(2).
           05  A-GRP.
               10  A-KEY        PIC X(2).
           05  B-KEY            PIC X(2).
           05  I-DATA           PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  A-GRP.
               10  A-KEY        PIC X(2) VALUE "QQ".
           05  B-KEY            PIC X(2) VALUE "ZZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-F.
           MOVE "P1AAX1FIRST" TO I-REC.
           WRITE I-REC INVALID KEY DISPLAY "W1 INVALID".
           MOVE "P2BBX2SECND" TO I-REC.
           WRITE I-REC INVALID KEY DISPLAY "W2 INVALID".
           MOVE "P3AAX3THIRD" TO I-REC.
           WRITE I-REC INVALID KEY DISPLAY "W3 INVALID".
           CLOSE IDX-F.
           OPEN INPUT IDX-F.
           MOVE "BB" TO A-KEY OF I-REC.
           READ IDX-F KEY IS A-KEY OF A-GRP OF I-REC
               INVALID KEY DISPLAY "ALT A BB INVALID".
           DISPLAY "ALT A BB " P-KEY " [" I-DATA "]".
           MOVE "AA" TO A-KEY OF I-REC.
           READ IDX-F KEY IS A-KEY OF I-REC
               INVALID KEY DISPLAY "ALT A AA INVALID".
           DISPLAY "ALT A AA " P-KEY " [" I-DATA "]".
           READ IDX-F NEXT AT END DISPLAY "ALT A NEXT END".
           DISPLAY "ALT A NEXT " P-KEY " [" I-DATA "]".
           MOVE "X3" TO B-KEY OF I-REC.
           READ IDX-F KEY IS B-KEY IN I-REC
               INVALID KEY DISPLAY "ALT B X3 INVALID".
           DISPLAY "ALT B X3 " P-KEY " [" I-DATA "]".
           CLOSE IDX-F.
           DISPLAY "WS " A-KEY OF WS-REC " " B-KEY OF WS-REC.
           EXIT PROGRAM.
       END PROGRAM G85BF2108.
      *>--- test
      *> id: pb5566-alternate-key-ambiguous
      *> rules: [1985-SR-IX.2.5.3-1]
      *>---
      *> kb/Work PB5566. §1985:IX.2.5.3 SR1 (cite.py: OK): "Data-name-1
      *> may be qualified." §1985:IV.4.3.8.1 SR3 requires qualification
      *> for each user-defined name explicitly referenced, and
      *> §2023:8.4.2.2.3 SR1 (cite.py: OK) requires that "uniqueness
      *> shall be established through a sequence of qualifiers". K is
      *> declared in the file's record and again in working storage, so
      *> the unqualified ALTERNATE RECORD KEY K names two items. The key's
      *> SR2 (the key lies in the file's record) is a constraint on the
      *> item, not a way to pick between two. A refusal at every
      *> edition: a compiler that quietly takes the record's K fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5566B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5566B.dat" ORGANIZATION INDEXED
               RECORD KEY IS FK
               ALTERNATE RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05 FK PIC XX.
           05 K PIC XX.
       WORKING-STORAGE SECTION.
       01  K PIC XX.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT F.
           CLOSE F.
           DISPLAY "RK"
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IX_2_5_3-2
      *> rules: [1985-SR-IX.2.5.3-2]
      *> portable: unverified
      *>---
      *> §1985:IX.2.5.3 SR2 (THE ALTERNATE RECORD KEY CLAUSE). A
      *> refusal: the rule forbids line 10 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL0863 there; a compiler that
      *> accepts it fails. Placed from written and run by the triage of
      *> the drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ALTKEY.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IDX-FILE ASSIGN TO "IDXF"
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS DYNAMIC
000900         RECORD KEY IS REC-KEY
001000         ALTERNATE RECORD KEY IS ALT-KEY.
001100 DATA DIVISION.
001200 FILE SECTION.
001300 FD  IDX-FILE.
001400 01  IDX-REC.
001500     05  REC-KEY  PIC X(5).
001600     05  ALT-KEY  PIC 9(5).
001700     05  REC-DATA PIC X(10).
001800 PROCEDURE DIVISION.
001900 MAIN-PARA.
002000     STOP RUN.
      *>--- test
      *> id: pb5361-alternate-key-sum-counter-85
      *> rules: [1985-SR-IX.2.5.3-2]
      *>---
      *> kb/Work PB5361. §1985:IX.2.5.3 SR2 (cite.py: OK): "Data-name-1
      *> must be defined as a data item of the category alphanumeric
      *> within a record description entry associated with the file-name
      *> to which the ALTERNATE RECORD KEY clause is subordinate." At
      *> COBOL-85 a sum counter is a data-name wherever it is written
      *> (§1985:XIII.3.9.3 SR10d), so ALTERNATE RECORD KEY IS KTOT names
      *> the counter, which lies in no record of PFILE and is numeric:
      *> SR2 is the rule it breaks. The refusal must name that 1985
      *> rule, never the 2023 section rule (§2023:13.8.6.2.3) COBOL-85
      *> does not have. A refusal at 85: a compiler that accepts it
      *> fails, and one that cites a 2023 clause fails the expect text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5361D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "pb5361d.txt".
           SELECT PFILE ASSIGN TO "pb5361dp.txt" ORGANIZATION INDEXED
               ACCESS MODE SEQUENTIAL RECORD KEY IS PK
               ALTERNATE RECORD KEY IS KTOT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       FD  PFILE.
       01  PREC.
           05  PK PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-V PIC 9 VALUE 2.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL PAGE LIMIT 20 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE W-V.
       01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  KTOT COLUMN 1 PIC 9(3) SUM W-V.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IX_2_5_3-3
      *> rules: [1985-SR-IX.2.5.3-3, 2002-SR-12.3.4.5.2-3]
      *> portable: unverified
      *>---
      *> §1985:IX.2.5.3 SR3 (THE ALTERNATE RECORD KEY CLAUSE). A refusal: Data-name-1
      *> must not reference a group item that contains a variable
      *> occurrence data item, and line 10 below names the group IG, which
      *> holds an OCCURS DEPENDING ON table. WiseOwl refuses it at 85
      *> and 2002 with COBOL0863 (kb/Work PB5445); a compiler that accepts
      *> it fails. COBOL-2002 states the same refusal as §2002:12.3.4.5.2 SR3:
      *> a group holding a variable-table OCCURS is a variable-length data
      *> item (§2002:13.16.36.3 GR8). 2014 and 2023 narrow that term, so
      *> the program translates there.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. AKODO.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IXF ASSIGN TO "AKODO.DAT"
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS DYNAMIC
000900           RECORD KEY IS IK
001000           ALTERNATE RECORD KEY IS IG.
001100 DATA DIVISION.
001200 FILE SECTION.
001300 FD  IXF.
001400 01  IXR.
001500     05  IK PIC X(3).
001600     05  IA PIC X(2).
001700     05  IG.
001800         10  IGN PIC 9.
001900         10  IGT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON IGN.
002000 PROCEDURE DIVISION.
002100 MAIN-PARA.
002200     OPEN OUTPUT IXF.
002300     CLOSE IXF.
002400     DISPLAY "DONE".
002500     STOP RUN.
