*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2650-rewrite-from-literal-85
*> rules: [FMT-14.9.35.2]
*> portable: unverified
*>---
      *> kb/Work PB2650 -- REWRITE record-name-1 FROM literal-1 below the
      *> edition that introduced the literal operand, written as the
      *> figurative constant SPACE (a literal: 8.3.3.6). ISO 1989:2023
      *> 14.9.35.2 prints FROM { identifier-1 | literal-1 }; X3.23-1985
      *> prints FROM identifier-1 only, so at COBOL-85 the literal sender
      *> is refused by the FROM-phrase edition gate (construct
      *> from-literal-2002, COBOL0871) - the gate RELEASE already had
      *> and REWRITE lacked. The positive is 2002/pb2650_from_literal.
      *> The same program with FROM W-REC (an identifier) compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2650R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb2650r.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-REC PIC X(5) VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F.
           READ F.
           REWRITE F-REC FROM SPACE.
           CLOSE F.
           STOP RUN.
*>--- test
*> id: pb5579_rewrite_file
*> rules: [FMT-14.9.35.2, SR-14.9.35.3-10, GR-14.9.35.4-9, GR-14.9.35.4-2, SR-13.4.5.3-3]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB5579 - REWRITE FILE file-name-1 [RECORD] FROM { identifier-1 | literal-1 }, the FILE alternative of the
*> REWRITE statement (Annex A.4.13 item 1; required from COBOL-2002, §2002:3.1.1), on a sequential and an indexed file.
*> THE RULE (cite.py --check, each OK):
*>   §2002:14.8.33.3 GR8 "The result of execution of a REWRITE statement with the FILE phrase is equivalent to the
*>     execution of the following in the order specified: - The statement MOVE identifier-1 TO implicit-record-1 or
*>     MOVE literal-1 TO implicit-record-1 - The statement REWRITE implicit-record-1 where implicit-record-1 refers
*>     to the record area for file-name-1 and is treated: ... b) when identifier-1 does not reference an intrinsic
*>     function, as though implicit-record-1 were a record description entry subordinate to the file description
*>     entry having the same description as identifier-1, or c) when literal-1 is specified, as though
*>     implicit-record-1 were a record description entry subordinate to the file description entry having the same
*>     class, category, usage, and length as literal-1" (§2023:14.9.35.4 GR9).
*>   §2002:14.8.33.2 SR10 "If the FILE phrase is specified, the FROM phrase shall also be specified".
*> EXPECTED: the sequential file (an FD with no record description entries, RECORD CONTAINS 10, so only the FILE form
*> binds, §2023:13.4.5.3 SR3b) holds "OLD-RECORD", "SECOND-REC". After READ of the first record, REWRITE FILE FROM the
*> group W (4 digits "0042" then 6 characters "NEWREC") replaces it with the 10 bytes "0042NEWREC"; the second record is
*> rewritten FROM a 10-character literal "LIT-REWRIT". Read back: "0042NEWREC", "LIT-REWRIT". The indexed file's 9-byte
*> record "KEY-OLD-1" (prime key "KEY") is read by key and rewritten FROM W9, "KEY-NEW-9": the key is unchanged, so the
*> rewrite is valid, and the record read back is "KEY-NEW-9". Every REWRITE ends with status 00. Each leg can fail: a
*> REWRITE of the record area instead of the operand would leave the old content in place.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5579RW.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb5579rw.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
    SELECT FI ASSIGN TO "pb5579ri.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC RECORD KEY IS KEY1 FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F RECORD CONTAINS 10 CHARACTERS.
FD FI.
01 RI.
   05 KEY1 PIC X(3).
   05 DAT1 PIC X(6).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 W.
   05 N1 PIC 9(4) VALUE 42.
   05 C1 PIC X(6) VALUE "NEWREC".
01 W9 PIC X(9) VALUE "KEY-NEW-9".
01 BUF PIC X(10).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    WRITE FILE F FROM "OLD-RECORD".
    WRITE FILE F FROM "SECOND-REC".
    CLOSE F.
    OPEN I-O F.
    READ F INTO BUF.
    REWRITE FILE F FROM W.
    DISPLAY "RW1 " FS.
    READ F INTO BUF.
    REWRITE FILE F RECORD FROM "LIT-REWRIT".
    DISPLAY "RW2 " FS.
    CLOSE F.
    OPEN INPUT F.
    READ F INTO BUF.
    DISPLAY "[" BUF "]".
    READ F INTO BUF.
    DISPLAY "[" BUF "]".
    CLOSE F.
    OPEN OUTPUT FI.
    WRITE RI FROM "KEY-OLD-1".
    CLOSE FI.
    OPEN I-O FI.
    MOVE "KEY" TO KEY1.
    READ FI.
    REWRITE FILE FI FROM W9
        INVALID KEY DISPLAY "FI invalid " FS
        NOT INVALID KEY DISPLAY "FI rewritten " FS
    END-REWRITE.
    MOVE "KEY" TO KEY1.
    READ FI.
    DISPLAY "FI read [" RI "]".
    CLOSE FI.
    GOBACK.
END PROGRAM PB5579RW.
*>--- test
*> id: l1m8_rewrite_unsuccessful_no_update
*> rules: [GR-14.9.35.4-14]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> AT 2002 (the same program and .out, judged on the 2002 text):
      *>   §2002:14.8.33.3 GR14 "If the execution of the REWRITE
      *>   statement is unsuccessful, no logical record updating takes
      *>   place, the content of the record area is unaffected" (OK).
      *>   The statuses are the 2002 rules' own: L1 '49' GR2, L2 '43'
      *>   GR4, L3 '23' GR20, L4 '21' GR21, L5 '23' GR22, L6 '22'
      *>   GR24 c) with "the updating operation does not take place,
      *>   and the content of the record area is unaffected" (GR24);
      *>   GR12 keeps the file position indicator, so L2's READ gets
      *>   record 1 (each §2002:14.8.33.3, cite.py: OK). The '4x'
      *>   statuses are fatal and the implementor may continue "to the
      *>   end of the statement" (§2002:9.1.12, OK). The 2023 rule
      *>   numbers below are 2023's own.
      *> ISO §2023:14.9.35.4 GR14 — an unsuccessful REWRITE updates no record,
      *> leaves the record area as it was, and sets the I-O status
      *> GR14: "If the execution of the REWRITE statement is
      *>   unsuccessful, no logical record updating takes place, the
      *>   content of the record area is unaffected, and the I-O status
      *>   in the rewrite file connector is updated as indicated in
      *>   General rules 2, 5, 11, 16, 17, 20, 21, 22, 23, and 25."
      *>   cite.py: OK  §2023:14.9.35.4 GR14  (General rules)
      *> Six unsuccessful paths, each with a distinct record-area value
      *> moved in just before the REWRITE and a read-back of the file:
      *>   L1 GR3 "If the open mode is some other value or the file is
      *>      not open, the I-O status ... is set to '49'" (OK 3)).
      *>      S is open INPUT.
      *>   L2 GR5 sequential access: "the immediately previous
      *>      input-output statement ... shall have been a successfully
      *>      executed READ statement. If this is not true, the I-O
      *>      status ... is set to '43'" (OK 5)). The previous statement
      *>      is the OPEN I-O.
      *>   L3 GR21 relative random: "If the file does not contain the
      *>      record specified by the key, the invalid key condition
      *>      exists ... '23'" (OK 21)). Key 5 was never written.
      *>   L4 GR22 indexed sequential: the prime key "shall be equal to
      *>      the value of the prime record key of the last record read
      *>      ... If it is not ... '21'" (OK 22)). K1 was read; the
      *>      area is changed to key K2, a record that DOES exist - so
      *>      a wrong update would be visible as K2ZZZZ in the file.
      *>   L5 GR23 indexed random: "If there is no existing record in
      *>      the physical file with that prime record key ... '23'"
      *>      (OK 23)). K9 was never written.
      *>   L6 GR25 c) indexed random, ALTERNATE RECORD KEY without
      *>      DUPLICATES: "When an alternate record key of the record to
      *>      be replaced does not allow duplicates and the value of that
      *>      alternate record key is equal to the value of the
      *>      corresponding alternate record key of a record in that
      *>      physical file, the I-O status ... is set to '22'" (OK
      *>      25)), and "the updating operation does not take place, and
      *>      the content of the record area is unaffected" (OK 25)).
      *>      K1's alternate key is changed from A1 to A2, K2's. This is
      *>      the one listed path where the target record EXISTS under
      *>      a matching prime key, so an update-before-validate would
      *>      show as K1A2ZZ in the file.
      *> Transfer of control: L3-L5 carry INVALID KEY, so the "I" branch
      *>   runs (OK §2023:9.1.14 2)). L1/L2 are fatal-class '4x' statuses
      *>   (OK §2023:9.1.13.1 "Certain classes of I-O status values indicate
      *>   fatal exception conditions"): the implementor decides whether
      *>   the run unit continues; WiseOwl COBOL documents that it continues
      *>   at the end of the statement when a FILE STATUS clause is
      *>   present (docs/CONFORMANCE.md, A.1 item 103).
      *> The read-back after each leg re-reads every record written at
      *>   setup (and, for L3/L5, READs the missing key: '23' again),
      *>   so a leg that updated the file would show a changed value.
      *>   GR13 (OK 13)): the file position indicator is not affected,
      *>   so L2's first READ after the failed REWRITE returns record 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M8RU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "l1m8ru-s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S-ST.
           SELECT R ASSIGN TO "l1m8ru-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS R-KEY
               FILE STATUS IS R-ST.
           SELECT X ASSIGN TO "l1m8ru-x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-KEY
               FILE STATUS IS X-ST.
           SELECT Y ASSIGN TO "l1m8ru-y.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS Y-KEY
               FILE STATUS IS Y-ST.
           SELECT Z ASSIGN TO "l1m8ru-z.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS Z-KEY
               ALTERNATE RECORD KEY IS Z-ALT
               FILE STATUS IS Z-ST.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(6).
       FD R.
       01 R-REC PIC X(6).
       FD X.
       01 X-REC.
          05 X-KEY PIC XX.
          05 X-DAT PIC X(4).
       FD Y.
       01 Y-REC.
          05 Y-KEY PIC XX.
          05 Y-DAT PIC X(4).
       FD Z.
       01 Z-REC.
          05 Z-KEY PIC XX.
          05 Z-ALT PIC XX.
          05 Z-DAT PIC XX.
       WORKING-STORAGE SECTION.
       01 S-ST  PIC XX.
       01 R-ST  PIC XX.
       01 X-ST  PIC XX.
       01 Y-ST  PIC XX.
       01 Z-ST  PIC XX.
       01 R-KEY PIC 9(4).
       01 W-BR  PIC X.
       01 W1    PIC X(6).
       01 W2    PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT S.
           MOVE "AAAAAA" TO S-REC. WRITE S-REC.
           MOVE "BBBBBB" TO S-REC. WRITE S-REC.
           CLOSE S.
           OPEN OUTPUT R.
           MOVE 1 TO R-KEY. MOVE "AAAAAA" TO R-REC. WRITE R-REC.
           MOVE 2 TO R-KEY. MOVE "BBBBBB" TO R-REC. WRITE R-REC.
           CLOSE R.
           OPEN OUTPUT X.
           MOVE "K1AAAA" TO X-REC. WRITE X-REC.
           MOVE "K2BBBB" TO X-REC. WRITE X-REC.
           CLOSE X.
           OPEN OUTPUT Y.
           MOVE "K1AAAA" TO Y-REC. WRITE Y-REC.
           MOVE "K2BBBB" TO Y-REC. WRITE Y-REC.
           CLOSE Y.
           OPEN OUTPUT Z.
           MOVE "K1A1AA" TO Z-REC. WRITE Z-REC.
           MOVE "K2A2BB" TO Z-REC. WRITE Z-REC.
           CLOSE Z.
      *> L1 - open mode INPUT: '49'
           OPEN INPUT S.
           READ S.
           MOVE "ZZZZZZ" TO S-REC.
           REWRITE S-REC.
           DISPLAY "L1 " S-ST " [" S-REC "]".
           CLOSE S.
      *> L2 - no successful READ before the REWRITE: '43'
           OPEN I-O S.
           MOVE "YYYYYY" TO S-REC.
           REWRITE S-REC.
           DISPLAY "L2 " S-ST " [" S-REC "]".
           READ S. MOVE S-REC TO W1.
           READ S. MOVE S-REC TO W2.
           DISPLAY "L2 FILE " W1 " " W2.
           CLOSE S.
      *> L3 - relative random, no record 5: '23'
           OPEN I-O R.
           MOVE 5 TO R-KEY.
           MOVE "QQQQQQ" TO R-REC.
           MOVE "-" TO W-BR.
           REWRITE R-REC
               INVALID KEY MOVE "I" TO W-BR
               NOT INVALID KEY MOVE "N" TO W-BR
           END-REWRITE.
           DISPLAY "L3 " R-ST " " W-BR " [" R-REC "]".
           MOVE 1 TO R-KEY. READ R. MOVE R-REC TO W1.
           MOVE 2 TO R-KEY. READ R. MOVE R-REC TO W2.
           MOVE 5 TO R-KEY. READ R.
           DISPLAY "L3 FILE " W1 " " W2 " " R-ST.
           CLOSE R.
      *> L4 - indexed sequential, key changed K1 -> K2: '21'
           OPEN I-O X.
           READ X.
           MOVE "K2ZZZZ" TO X-REC.
           MOVE "-" TO W-BR.
           REWRITE X-REC
               INVALID KEY MOVE "I" TO W-BR
               NOT INVALID KEY MOVE "N" TO W-BR
           END-REWRITE.
           DISPLAY "L4 " X-ST " " W-BR " [" X-REC "]".
           CLOSE X.
           OPEN INPUT X.
           READ X. MOVE X-REC TO W1.
           READ X. MOVE X-REC TO W2.
           DISPLAY "L4 FILE " W1 " " W2.
           CLOSE X.
      *> L5 - indexed random, no record K9: '23'
           OPEN I-O Y.
           MOVE "K9ZZZZ" TO Y-REC.
           MOVE "-" TO W-BR.
           REWRITE Y-REC
               INVALID KEY MOVE "I" TO W-BR
               NOT INVALID KEY MOVE "N" TO W-BR
           END-REWRITE.
           DISPLAY "L5 " Y-ST " " W-BR " [" Y-REC "]".
           MOVE "K1" TO Y-KEY. READ Y. MOVE Y-REC TO W1.
           MOVE "K2" TO Y-KEY. READ Y. MOVE Y-REC TO W2.
           MOVE "K9" TO Y-KEY. READ Y.
           DISPLAY "L5 FILE " W1 " " W2 " " Y-ST.
           CLOSE Y.
      *> L6 - indexed random, duplicate no-DUPLICATES alternate key: '22'
           OPEN I-O Z.
           MOVE "K1A2ZZ" TO Z-REC.
           MOVE "-" TO W-BR.
           REWRITE Z-REC
               INVALID KEY MOVE "I" TO W-BR
               NOT INVALID KEY MOVE "N" TO W-BR
           END-REWRITE.
           DISPLAY "L6 " Z-ST " " W-BR " [" Z-REC "]".
           MOVE "K1" TO Z-KEY. READ Z. MOVE Z-REC TO W1.
           MOVE "K2" TO Z-KEY. READ Z. MOVE Z-REC TO W2.
           DISPLAY "L6 FILE " W1 " " W2.
           CLOSE Z.
           DISPLAY "END".
           GOBACK.
END PROGRAM L1M8RU.
*>--- test
*> id: pb1168_ls_rewrite_gr17
*> rules: [GR-14.9.35.4-14, GR-14.9.35.4-17]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1168 -- a REWRITE on a LINE sequential file compares
      *> the number of bytes in record-name-1, untrimmed, with the line.
      *>   python scripts/spec/cite.py --check 14.9.35.4 "is greater than
      *>   the number of bytes in the record being replaced, the
      *>   execution of the REWRITE statement is unsuccessful"
      *>                                    -> OK  §2023:14.9.35.4 17) (b)
      *>   python scripts/spec/cite.py --check 14.9.35.4 "then a
      *>   sufficient number of the space character is appended"
      *>                                    -> OK  §2023:14.9.35.4 17) (c)
      *> F is RECORD VARYING, so GR16's equality rule -- stated "For a
      *> record sequential file" -- is not this file's rule: R1's 10
      *> bytes are FEWER than the 20 of the line being replaced, so
      *> GR17 c) space-fills R1 to 20 and the REWRITE succeeds ('00');
      *> the line becomes SHORT followed by 15 spaces. G1 is 10 bytes
      *> and G's line is AB (2 bytes -- the WRITE did not transfer the
      *> trailing spaces, §2023:14.9.51.4 GR21): 10 is GREATER than 2, so
      *> GR17 b) makes the REWRITE unsuccessful ('44') and the line
      *> stays AB. GR17 has no trailing-space rule: comparing HI's
      *> trimmed length (2) instead would have replaced the line.
      *> The lines are read back through a second FD over each file
      *> with a ONE-character record sequential record (§2023:12.4.5.10.3
      *> GR3), counting the characters before the line delimiter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1168LS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1168lf.txt"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS ST.
           SELECT G ASSIGN TO "pb1168lg.txt"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS ST.
           SELECT FB ASSIGN TO "pb1168lf.txt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT GB ASSIGN TO "pb1168lg.txt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS.
       01 R1 PIC X(10).
       01 R2 PIC X(20).
       FD G.
       01 G1 PIC X(10).
       FD FB.
       01 FB-REC PIC X.
       FD GB.
       01 GB-REC PIC X.
       WORKING-STORAGE SECTION.
       01 ST     PIC XX.
       01 WS-EOF PIC X.
       01 WS-N   PIC 99.
       01 WS-TXT PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE ALL "B" TO R2
           WRITE R2
           CLOSE F
           OPEN I-O F
           READ F
           MOVE "SHORT" TO R1
           REWRITE R1
           DISPLAY "LS-VAR-SHORTER=" ST
           CLOSE F
           OPEN OUTPUT G
           MOVE "AB" TO G1
           WRITE G1
           CLOSE G
           OPEN I-O G
           READ G
           MOVE "HI" TO G1
           REWRITE G1
           DISPLAY "LS-10-ON-2=" ST
           CLOSE G
           MOVE "N" TO WS-EOF
           MOVE 0 TO WS-N
           MOVE SPACES TO WS-TXT
           OPEN INPUT FB
           PERFORM UNTIL WS-EOF = "Y"
               READ FB
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF FB-REC = X"0D" OR FB-REC = X"0A"
                           MOVE "Y" TO WS-EOF
                       ELSE
                           ADD 1 TO WS-N
                           MOVE FB-REC TO WS-TXT(WS-N:1)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE FB
           DISPLAY "FLINE=" WS-TXT "|" WS-N
           MOVE "N" TO WS-EOF
           MOVE 0 TO WS-N
           MOVE SPACES TO WS-TXT
           OPEN INPUT GB
           PERFORM UNTIL WS-EOF = "Y"
               READ GB
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF GB-REC = X"0D" OR GB-REC = X"0A"
                           MOVE "Y" TO WS-EOF
                       ELSE
                           ADD 1 TO WS-N
                           MOVE GB-REC TO WS-TXT(WS-N:1)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE GB
           DISPLAY "GLINE=" WS-TXT "|" WS-N
           GOBACK.
END PROGRAM PB1168LS.
*>--- test
*> id: pb1907_past_record_whole_record
*> rules: [GR-14.9.35.4-15, GR-14.9.51.4-13]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1907 - the cases where record-name-1 is the WHOLE record,
      *> so 14.9.51.4 GR13 / 14.9.35.4 GR15 (Annex A.2 items 64 and 49) have
      *> no bytes outside it to leave undefined. They bound determination
      *> D-WRT1 (docs/CONFORMANCE.md 3): the record area's content goes past
      *> record-name-1 only where the standard takes the number of bytes from
      *> somewhere other than record-name-1 (DEPENDING ON, or the fixed
      *> length integer-1 of a Format 1 file), and never into a LINE
      *> SEQUENTIAL file, whose transfer the standard defines outright.
      *>
      *> Every case writes a 5-byte record-name-1 with the Z's of a 20-byte
      *> record sharing its area, then reads the record back INTO WS-OUT,
      *> which carries exactly the bytes of the record read (14.9.30.4 GR4 b),
      *> 13.18.43.4 GR16): a Z in WS-OUT would be a byte of the area that the
      *> record must not hold.
      *>
      *> EXPECTED VALUES (derived from the rule, not from a run):
      *>   L1  LINE SEQUENTIAL, no DEPENDING: 14.9.51.4 GR21 drops spaces to
      *>       the right of the rightmost non-space character, and GR13 b)
      *>       makes the record the 5 bytes of record-name-1: ABCDE.
      *>   L2  LINE SEQUENTIAL with DEPENDING ON 12: GR22 fills the record
      *>       "to the right of the rightmost non-space character with one
      *>       or more space characters": ABCDE then spaces, never Z.
      *>   L3  LINE SEQUENTIAL REWRITE of a longer record by a shorter
      *>       record-name-1: 14.9.35.4 GR17 c) appends spaces to reach the
      *>       length of the record being replaced: klmno then spaces.
      *>   N1  RECORD VARYING 5 TO 20 without DEPENDING ON: GR13 b) the
      *>       record is the 5 bytes of record-name-1.
      *> COBOL-2002 states the same rules: §2002:14.8.47.3 GR12 (WRITE)
      *> and §2002:14.8.33.3 GR15 (REWRITE), 2002 Annex B.2 items 68, 48.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907NP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "pb1907np-l1.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS LF-ST.
           SELECT LD ASSIGN TO "pb1907np-l2.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS LD-ST.
           SELECT LR ASSIGN TO "pb1907np-l3.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS LR-ST.
           SELECT NF ASSIGN TO "pb1907np-n1.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS NF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  LF.
       01  LF-SHORT          PIC X(5).
       01  LF-LONG           PIC X(20).
       FD  LD
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON LD-LEN.
       01  LD-SHORT          PIC X(5).
       01  LD-LONG           PIC X(20).
       FD  LR.
       01  LR-SHORT          PIC X(5).
       01  LR-LONG           PIC X(20).
       FD  NF
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS.
       01  NF-SHORT          PIC X(5).
       01  NF-LONG           PIC X(20).
       WORKING-STORAGE SECTION.
       01  LF-ST             PIC XX.
       01  LD-ST             PIC XX.
       01  LR-ST             PIC XX.
       01  NF-ST             PIC XX.
       01  LD-LEN            PIC 99.
       01  WS-OUT            PIC X(20).
       PROCEDURE DIVISION.
           OPEN OUTPUT LF LD LR NF.
      *> L1
           MOVE ALL "Z" TO LF-LONG
           MOVE "ABCDE" TO LF-SHORT
           WRITE LF-SHORT
           DISPLAY "L1 WRITE=" LF-ST
      *> L2
           MOVE ALL "Z" TO LD-LONG
           MOVE "ABCDE" TO LD-SHORT
           MOVE 12 TO LD-LEN
           WRITE LD-SHORT
           DISPLAY "L2 WRITE=" LD-ST
      *> L3 - a 15-character record, replaced below by a 5-byte one.
           MOVE "ABCDEFGHIJKLMNO" TO LR-LONG
           WRITE LR-LONG
           DISPLAY "L3 WRITE=" LR-ST
      *> N1
           MOVE ALL "Z" TO NF-LONG
           MOVE "ABCDE" TO NF-SHORT
           WRITE NF-SHORT
           DISPLAY "N1 WRITE=" NF-ST
           CLOSE LF LD LR NF
           OPEN INPUT LF LD NF
           OPEN I-O LR
           READ LF INTO WS-OUT
           DISPLAY "L1 READ=" LF-ST " [" WS-OUT "]"
           READ LD INTO WS-OUT
           DISPLAY "L2 READ=" LD-ST " [" WS-OUT "]"
           READ NF INTO WS-OUT
           DISPLAY "N1 READ=" NF-ST " [" WS-OUT "]"
           READ LR
           MOVE ALL "Z" TO LR-LONG
           MOVE "klmno" TO LR-SHORT
           REWRITE LR-SHORT
           DISPLAY "L3 REWRITE=" LR-ST
           CLOSE LF LD NF LR
           OPEN INPUT LR
           READ LR INTO WS-OUT
           DISPLAY "L3 READ=" LR-ST " [" WS-OUT "]"
           CLOSE LR
           GOBACK.
END PROGRAM PB1907NP.
*>--- test
*> id: l1_rewrite_alt_key_suppress
*> rules: [GR-14.9.35.4-24]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 14.9.35.4 GR24 - the two SUPPRESS WHEN sub-rules of REWRITE's
      *> alternate-key repositioning, and its two closing sentences.  The
      *> a)/b) halves are pinned by l1_rewrite_alt_key_order; this program
      *> exercises the halves that only a SUPPRESS WHEN key can reach.
      *> GR24, second SUPPRESS WHEN sub-rule: "If alternate record key
      *>   suppression is specified for this alternate record key and the
      *>   value of this alternate record key is now equal to its key
      *>   suppression value: 1. the access path to the record using this
      *>   alternate record key shall no longer be provided, and 2. the
      *>   record shall be logically repositioned so that it will not be
      *>   found when accessed using this alternate record key."
      *> GR24, first SUPPRESS WHEN sub-rule: "If the SUPPRESS WHEN phrase
      *>   is specified ... and the value of the alternate record key is
      *>   no longer equal to the literal specified in that phrase: 1. an
      *>   access path to this record using this key of reference shall be
      *>   provided, and 2. the record shall be logically positioned so
      *>   that it will be found when accessed using the alternate record
      *>   key."  GR24 b) fixes WHERE: "logically positioned last within
      *>   the set of duplicate records".
      *> GR24, closing sentences: "Any number of records may have the same
      *>   alternate key value equal to its key suppression value without
      *>   requiring the DUPLICATES phrase to be specified for that key.
      *>   Key entries that are suppressed shall not cause a duplicate key
      *>   condition to exist."
      *> Supporting: 12.4.5.6.4 GR6 (a suppressed key provides no access
      *>   path); 14.9.30.4 c) ("any record identified as being suppressed
      *>   ... is not considered to exist"); 14.9.30.4 GR26 (duplicates come
      *>   back in release order) and GR27 a) ('02' when the record that
      *>   FOLLOWS duplicates the alternate key of reference); 9.1.13.2
      *>   2 c) ('02' when the record just written CREATED a duplicate key
      *>   value for an alternate key that allows duplicates).
      *> SUPPRESS WHEN is a COBOL-2023 addition (Annex E.3.3 item 42).
      *>
      *> Released 01/AA/P1, 02/BB/P2, 03/AA/P3 - release ordinals 1,2,3.
      *>   R-A1 (DUPLICATES, SUPPRESS WHEN "XX"): AA(01,03) BB(02)
      *>   R-A2 (no DUPLICATES, SUPPRESS WHEN "ZZ"): P1(01) P2(02) P3(03)
      *> LEG A - the baseline walks.  A1: 01,03,02 - 01 reports '02'
      *>   because 03 follows it with the same AA.  A2: 01,02,03 all '00'.
      *> LEG B - REWRITE 01 setting R-A1 to the suppression value "XX".
      *>   The key is suppressed, so it is skipped for uniqueness and
      *>   creates nothing: '00'.  Its A1 access path is withdrawn, so the
      *>   A1 walk is 03,02 and 01 is gone; 03 no longer has an AA
      *>   follower, so it reports '00'.
      *> LEG C - REWRITE 01 setting R-A1 back to "AA".  The key stops being
      *>   suppressed: the access path is restored and GR24 b) puts the
      *>   record LAST in the AA duplicate set - so the walk is 03,01,02,
      *>   the reverse of leg A's 01,03 within AA.  The REWRITE CREATED a
      *>   duplicate under a DUPLICATES key, so 9.1.13.2 2 c) gives '02'.
      *> LEG D - R-A2 has NO DUPLICATES phrase.  REWRITE 02 and then 03
      *>   both to R-A2 = "ZZ", the suppression value.  Two records now
      *>   share that value under a key with no DUPLICATES: GR24's closing
      *>   sentences make both REWRITEs '00', not the '22' a real duplicate
      *>   would raise, and the A2 walk finds only 01.
      *> LEG E - CLOSE and re-OPEN: both the restored A1 position and the
      *>   two withdrawn A2 paths survive the physical file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RWSUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1rwsup.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-A1 WITH DUPLICATES
                   SUPPRESS WHEN "XX"
               ALTERNATE RECORD KEY IS R-A2
                   SUPPRESS WHEN "ZZ"
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-A1  PIC X(2).
          05 R-A2  PIC X(2).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       01 WS-TAG PIC X.
       01 WS-EOF PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "01" TO R-KEY.
           MOVE "AA" TO R-A1.
           MOVE "P1" TO R-A2.
           WRITE R.
           MOVE "02" TO R-KEY.
           MOVE "BB" TO R-A1.
           MOVE "P2" TO R-A2.
           WRITE R.
           MOVE "03" TO R-KEY.
           MOVE "AA" TO R-A1.
           MOVE "P3" TO R-A2.
           WRITE R.
           CLOSE F.
           OPEN I-O F.
      *> LEG A - baseline.
           MOVE "A" TO WS-TAG.
           PERFORM WALK-A1.
           PERFORM WALK-A2.
      *> LEG B - R-A1 of record 01 ENTERS suppression.
           MOVE "01" TO R-KEY.
           READ F KEY IS R-KEY
               INVALID KEY DISPLAY "B-READ-INV"
           END-READ.
           MOVE "XX" TO R-A1.
           REWRITE R INVALID KEY DISPLAY "B-RW-INV" END-REWRITE.
           DISPLAY "BW=" F-ST.
           MOVE "B" TO WS-TAG.
           PERFORM WALK-A1.
      *> LEG C - R-A1 of record 01 LEAVES suppression, back into AA.
           MOVE "01" TO R-KEY.
           READ F KEY IS R-KEY
               INVALID KEY DISPLAY "C-READ-INV"
           END-READ.
           MOVE "AA" TO R-A1.
           REWRITE R INVALID KEY DISPLAY "C-RW-INV" END-REWRITE.
           DISPLAY "CW=" F-ST.
           MOVE "C" TO WS-TAG.
           PERFORM WALK-A1.
      *> LEG D - two records take the suppression value of a key that has
      *> no DUPLICATES phrase.
           MOVE "02" TO R-KEY.
           READ F KEY IS R-KEY
               INVALID KEY DISPLAY "D1-READ-INV"
           END-READ.
           MOVE "ZZ" TO R-A2.
           REWRITE R INVALID KEY DISPLAY "D1-RW-INV" END-REWRITE.
           DISPLAY "DW1=" F-ST.
           MOVE "03" TO R-KEY.
           READ F KEY IS R-KEY
               INVALID KEY DISPLAY "D2-READ-INV"
           END-READ.
           MOVE "ZZ" TO R-A2.
           REWRITE R INVALID KEY DISPLAY "D2-RW-INV" END-REWRITE.
           DISPLAY "DW2=" F-ST.
           MOVE "D" TO WS-TAG.
           PERFORM WALK-A2.
           CLOSE F.
      *> LEG E - both survive the physical file.
           OPEN INPUT F.
           MOVE "E" TO WS-TAG.
           PERFORM WALK-A1.
           PERFORM WALK-A2.
           CLOSE F.
           GOBACK.
       WALK-A1.
           MOVE 0 TO WS-EOF.
           MOVE LOW-VALUES TO R-A1.
           START F KEY IS NOT LESS R-A1
               INVALID KEY DISPLAY "W1-START-INV"
           END-START.
           PERFORM UNTIL WS-EOF = 1
               READ F NEXT
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                       DISPLAY WS-TAG "1=" R-KEY " " R-A1 " " F-ST
               END-READ
           END-PERFORM.
       WALK-A2.
           MOVE 0 TO WS-EOF.
           MOVE LOW-VALUES TO R-A2.
           START F KEY IS NOT LESS R-A2
               INVALID KEY DISPLAY "W2-START-INV"
           END-START.
           PERFORM UNTIL WS-EOF = 1
               READ F NEXT
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                       DISPLAY WS-TAG "2=" R-KEY " " R-A2 " " F-ST
               END-READ
           END-PERFORM.
END PROGRAM L1RWSUP.
*>--- test
*> id: pb753_shared_read_coherence_2002
*> rules: [GR-14.9.35.4-4]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB753R02.
      *> kb/Work PB753 at the COBOL-2002 FLOOR - a READ delivers the record the PHYSICAL
      *> FILE holds NOW, never an image a sibling connector has already
      *> REWRITTEN and that this connector merely has in a buffer.
      *>
      *> THE RULES.
      *> 14.9.35.4 GR4: "The successful execution of the REWRITE
      *> statement releases a logical record to the operating
      *> environment." So a '00' from the sibling's REWRITE is a promise
      *> that the record IS in the physical file.
      *> 14.9.51.4 GR12 says the same of WRITE, which is why the APPEND
      *> leg below is a control and not a second defect.
      *> 9.1.15 3): "The sharing with all other mode allows concurrent
      *> access to a physical file through other file connectors
      *> specifying input, I-O, or extend mode" - the shape is legal,
      *> explicitly, and 14.9.27.4 Table 19 makes ALL OTHER/I-O against
      *> ALL OTHER/INPUT a Normal open.
      *> 14.9.30.4 GR21 c): the record selected by a sequential READ is
      *> "the first existing record IN THE PHYSICAL FILE whose relative
      *> key number is greater than the file position indicator if NEXT
      *> is specified or implied", and d): "If a record is found
      *> according to the above rules, the record is made available in
      *> the record area associated with file-name-1". THE PHYSICAL
      *> FILE, at the READ - not a snapshot of what it said earlier.
      *>
      *> WHY 300 RECORDS. The reader's read-ahead is 1024 characters;
      *> 300 four-byte records is 1200 bytes, so the file cannot sit
      *> inside one buffer and the staleness is a property of the
      *> mechanism rather than of the file size. Record 3 is inside the
      *> buffer the reader filled taking record 1, which is what makes
      *> the measurement about the buffer.
      *>
      *> EVERY EXPECTED VALUE. Each leg seeds 300 "OLD" records through
      *> an exclusive connector, opens a reader INPUT and takes record 1
      *> (=OLD), opens a sibling I-O connector, reads to record 3,
      *> REWRITEs it to NEW (GR4 releases it) and closes; the reader
      *> then takes records 2 and 3. Record 2 was not rewritten, so it
      *> is OLD; record 3 WAS, so GR21 c)/d) require NEW. Every status
      *> is '00' - 9.1.13.2 item 1, successful completion - and no
      *> status anywhere reports staleness, which is why a wrong answer
      *> here is silent.
      *>
      *> THE N- LEG (formerly the CLAUSE-LESS LEG). RE-DERIVED BY kb/Work
      *> PB322: it carried no SHARING and no LOCK MODE clause anywhere,
      *> because kb/Work PB740 had made Table 19 admit such a pair on one
      *> physical file while 9.1.15's implementor default was undetermined.
      *> The default is now determined (docs/CONFORMANCE.md DOC-A.1-77 and
      *> DOC-A.1-131): OPEN INPUT is SHARING WITH READ ONLY and OPEN I-O
      *> is SHARING WITH NO OTHER, and Table 19 refuses that pair '61'
      *> (see 2002/pb322_default_sharing_by_open_mode). NR and NW below
      *> therefore declare SHARING WITH ALL OTHER with the LOCK MODE clause
      *> 14.9.27.3 SR8 couples to it, and the leg keeps the stricter
      *> SEQUENCE it was built for:
      *>
      *> THE N- LEG USES A DIFFERENT SEQUENCE THAN THE F-/V-/L- LEGS. It
      *> re-fills its read-ahead AFTER the sibling's OPEN (N-R2) and reads
      *> on while the sibling is STILL OPEN (N-R3, N-R4), so no OPEN or
      *> CLOSE of the sibling sits between the fill and the read and
      *> nothing but the coherence rule can deliver the rewritten record.
      *> The sibling REWRITEs ordinal 4 here, so N-R3 is OLD and N-R4 is
      *> NEW.
      *>
      *> THE APPEND CONTROL (A-) is the leg that was already correct and
      *> shall stay correct: a reader can only have buffered what
      *> existed, so a record a sibling adds after the reader has
      *> consumed the file is delivered (14.9.51.4 GR12 released it).
      *>
      *> THE KEYED CONTROLS (R-, X-) were already correct for the reason
      *> that names the fix: RELATIVE and INDEXED connectors over one
      *> host path share ONE record store (kb/Work PB143), so a
      *> sibling's REWRITE is visible the instant it happens. 14.9.35.4
      *> GR4 is the same rule for them; only the medium differs.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "pb753f2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT FR ASSIGN TO "pb753f2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT FW ASSIGN TO "pb753f2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
           SELECT VS ASSIGN TO "pb753v2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT VR ASSIGN TO "pb753v2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT VW ASSIGN TO "pb753v2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
           SELECT NS ASSIGN TO "pb753n2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT NR ASSIGN TO "pb753n2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT NW ASSIGN TO "pb753n2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
           SELECT APS ASSIGN TO "pb753a2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT APR ASSIGN TO "pb753a2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT APW ASSIGN TO "pb753a2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
           SELECT RS ASSIGN TO "pb753r2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK-S
               FILE STATUS IS ST-S.
           SELECT RR ASSIGN TO "pb753r2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK-R
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT RW ASSIGN TO "pb753r2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK-W
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
           SELECT XS ASSIGN TO "pb753x2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XS-KEY
               FILE STATUS IS ST-S.
           SELECT XR ASSIGN TO "pb753x2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XR-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT XW ASSIGN TO "pb753x2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XW-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 FS-REC PIC X(4).
       FD FR.
       01 FR-REC PIC X(4).
       FD FW.
       01 FW-REC PIC X(4).
       FD NS.
       01 NS-REC PIC X(4).
       FD NR.
       01 NR-REC PIC X(4).
       FD NW.
       01 NW-REC PIC X(4).
       FD APS.
       01 APS-REC PIC X(4).
       FD APR.
       01 APR-REC PIC X(4).
       FD APW.
       01 APW-REC PIC X(4).
       FD VS RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01 VS-REC PIC X(8).
       FD VR RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01 VR-REC PIC X(8).
       FD VW RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01 VW-REC PIC X(8).
       FD RS.
       01 RS-REC PIC X(4).
       FD RR.
       01 RR-REC PIC X(4).
       FD RW.
       01 RW-REC PIC X(4).
       FD XS.
       01 XS-REC.
          05 XS-KEY PIC X(4).
          05 XS-VAL PIC X(4).
       FD XR.
       01 XR-REC.
          05 XR-KEY PIC X(4).
          05 XR-VAL PIC X(4).
       FD XW.
       01 XW-REC.
          05 XW-KEY PIC X(4).
          05 XW-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST-S PIC XX.
       01 ST-R PIC XX.
       01 ST-W PIC XX.
       01 RK-S PIC 9(4).
       01 RK-R PIC 9(4).
       01 RK-W PIC 9(4).
       01 I    PIC 9(4).
       01 KEYX PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> F
           OPEN OUTPUT FS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 300
             MOVE "OLD " TO FS-REC
             WRITE FS-REC
           END-PERFORM
           CLOSE FS
           OPEN INPUT FR
           READ FR AT END CONTINUE END-READ
           DISPLAY "F-R1=" FR-REC
           OPEN I-O FW
           DISPLAY "F-IO=" ST-W
           READ FW AT END CONTINUE END-READ
           READ FW AT END CONTINUE END-READ
           READ FW AT END CONTINUE END-READ
           MOVE "NEW " TO FW-REC
           REWRITE FW-REC
           DISPLAY "F-RW=" ST-W
           CLOSE FW
           READ FR AT END CONTINUE END-READ
           DISPLAY "F-R2=" FR-REC
           READ FR AT END CONTINUE END-READ
           DISPLAY "F-R3=" FR-REC
           CLOSE FR
      *> V
           OPEN OUTPUT VS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 300
             MOVE "OLD " TO VS-REC
             WRITE VS-REC
           END-PERFORM
           CLOSE VS
           OPEN INPUT VR
           READ VR AT END CONTINUE END-READ
           DISPLAY "V-R1=" VR-REC
           OPEN I-O VW
           DISPLAY "V-IO=" ST-W
           READ VW AT END CONTINUE END-READ
           READ VW AT END CONTINUE END-READ
           READ VW AT END CONTINUE END-READ
           MOVE "NEW " TO VW-REC
           REWRITE VW-REC
           DISPLAY "V-RW=" ST-W
           CLOSE VW
           READ VR AT END CONTINUE END-READ
           DISPLAY "V-R2=" VR-REC
           READ VR AT END CONTINUE END-READ
           DISPLAY "V-R3=" VR-REC
           CLOSE VR
      *> N
           OPEN OUTPUT NS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 300
             MOVE "OLD " TO NS-REC
             WRITE NS-REC
           END-PERFORM
           CLOSE NS
           OPEN INPUT NR
           READ NR AT END CONTINUE END-READ
           DISPLAY "N-R1=" NR-REC
           OPEN I-O NW
           DISPLAY "N-IO=" ST-W
           READ NR AT END CONTINUE END-READ
           DISPLAY "N-R2=" NR-REC
           READ NW AT END CONTINUE END-READ
           READ NW AT END CONTINUE END-READ
           READ NW AT END CONTINUE END-READ
           READ NW AT END CONTINUE END-READ
           MOVE "NEW " TO NW-REC
           REWRITE NW-REC
           DISPLAY "N-RW=" ST-W
           READ NR AT END CONTINUE END-READ
           DISPLAY "N-R3=" NR-REC
           READ NR AT END CONTINUE END-READ
           DISPLAY "N-R4=" NR-REC
           CLOSE NW
           CLOSE NR
      *> A - the control: a record a sibling ADDS is delivered
           OPEN OUTPUT APS
           MOVE "OLD " TO APS-REC
           WRITE APS-REC
           CLOSE APS
           OPEN INPUT APR
           READ APR AT END CONTINUE END-READ
           DISPLAY "A-R1=" APR-REC
           OPEN EXTEND APW
           MOVE "APPD" TO APW-REC
           WRITE APW-REC
           DISPLAY "A-W=" ST-W
           CLOSE APW
           READ APR AT END CONTINUE END-READ
           DISPLAY "A-R2=" APR-REC
           CLOSE APR
      *> R - RELATIVE, already correct (one shared store)
           OPEN OUTPUT RS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 300
             MOVE "OLD " TO RS-REC
             WRITE RS-REC
           END-PERFORM
           CLOSE RS
           OPEN INPUT RR
           READ RR AT END CONTINUE END-READ
           DISPLAY "R-R1=" RR-REC
           OPEN I-O RW
           READ RW AT END CONTINUE END-READ
           READ RW AT END CONTINUE END-READ
           READ RW AT END CONTINUE END-READ
           MOVE "NEW " TO RW-REC
           REWRITE RW-REC
           DISPLAY "R-RW=" ST-W
           CLOSE RW
           READ RR AT END CONTINUE END-READ
           DISPLAY "R-R2=" RR-REC
           READ RR AT END CONTINUE END-READ
           DISPLAY "R-R3=" RR-REC
           CLOSE RR
      *> X - INDEXED, already correct (one shared store)
           OPEN OUTPUT XS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 300
             MOVE I TO KEYX
             MOVE KEYX TO XS-KEY
             MOVE "OLD " TO XS-VAL
             WRITE XS-REC
           END-PERFORM
           CLOSE XS
           OPEN INPUT XR
           READ XR AT END CONTINUE END-READ
           DISPLAY "X-R1=" XR-REC
           OPEN I-O XW
           READ XW AT END CONTINUE END-READ
           READ XW AT END CONTINUE END-READ
           READ XW AT END CONTINUE END-READ
           MOVE "NEW " TO XW-VAL
           REWRITE XW-REC
           DISPLAY "X-RW=" ST-W
           CLOSE XW
           READ XR AT END CONTINUE END-READ
           DISPLAY "X-R2=" XR-REC
           READ XR AT END CONTINUE END-READ
           DISPLAY "X-R3=" XR-REC
           CLOSE XR
           GOBACK.
END PROGRAM PB753R02.
*>--- test
*> id: pb753_shared_read_coherence_2023
*> rules: [GR-14.9.35.4-4]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB753RDC.
      *> kb/Work PB753 - a READ delivers the record the PHYSICAL
      *> FILE holds NOW, never an image a sibling connector has already
      *> REWRITTEN and that this connector merely has in a buffer.
      *>
      *> THE RULES.
      *> 14.9.35.4 GR4: "The successful execution of the REWRITE
      *> statement releases a logical record to the operating
      *> environment." So a '00' from the sibling's REWRITE is a promise
      *> that the record IS in the physical file.
      *> 14.9.51.4 GR12 says the same of WRITE, which is why the APPEND
      *> leg below is a control and not a second defect.
      *> 9.1.15 3): "The sharing with all other mode allows concurrent
      *> access to a physical file through other file connectors
      *> specifying input, I-O, or extend mode" - the shape is legal,
      *> explicitly, and 14.9.27.4 Table 19 makes ALL OTHER/I-O against
      *> ALL OTHER/INPUT a Normal open.
      *> 14.9.30.4 GR21 c): the record selected by a sequential READ is
      *> "the first existing record IN THE PHYSICAL FILE whose relative
      *> key number is greater than the file position indicator if NEXT
      *> is specified or implied", and d): "If a record is found
      *> according to the above rules, the record is made available in
      *> the record area associated with file-name-1". THE PHYSICAL
      *> FILE, at the READ - not a snapshot of what it said earlier.
      *>
      *> WHY 300 RECORDS. The reader's read-ahead is 1024 characters;
      *> 300 four-byte records is 1200 bytes, so the file cannot sit
      *> inside one buffer and the staleness is a property of the
      *> mechanism rather than of the file size. Record 3 is inside the
      *> buffer the reader filled taking record 1, which is what makes
      *> the measurement about the buffer.
      *>
      *> EVERY EXPECTED VALUE. Each leg seeds 300 "OLD" records through
      *> an exclusive connector, opens a reader INPUT and takes record 1
      *> (=OLD), opens a sibling I-O connector, reads to record 3,
      *> REWRITEs it to NEW (GR4 releases it) and closes; the reader
      *> then takes records 2 and 3. Record 2 was not rewritten, so it
      *> is OLD; record 3 WAS, so GR21 c)/d) require NEW. Every status
      *> is '00' - 9.1.13.2 item 1, successful completion - and no
      *> status anywhere reports staleness, which is why a wrong answer
      *> here is silent.
      *>
      *> THE N- LEG (formerly the CLAUSE-LESS LEG). RE-DERIVED BY kb/Work
      *> PB322: it carried no SHARING and no LOCK MODE clause anywhere,
      *> because kb/Work PB740 had made Table 19 admit such a pair on one
      *> physical file while 9.1.15's implementor default was undetermined.
      *> The default is now determined (docs/CONFORMANCE.md DOC-A.1-77 and
      *> DOC-A.1-131): OPEN INPUT is SHARING WITH READ ONLY and OPEN I-O
      *> is SHARING WITH NO OTHER, and Table 19 refuses that pair '61'
      *> (see 2002/pb322_default_sharing_by_open_mode). NR and NW below
      *> therefore declare SHARING WITH ALL OTHER with the LOCK MODE clause
      *> 14.9.27.3 SR8 couples to it, and the leg keeps the stricter
      *> SEQUENCE it was built for:
      *>
      *> THE N- LEG USES A DIFFERENT SEQUENCE THAN THE F-/V-/L- LEGS. It
      *> re-fills its read-ahead AFTER the sibling's OPEN (N-R2) and reads
      *> on while the sibling is STILL OPEN (N-R3, N-R4), so no OPEN or
      *> CLOSE of the sibling sits between the fill and the read and
      *> nothing but the coherence rule can deliver the rewritten record.
      *> The sibling REWRITEs ordinal 4 here, so N-R3 is OLD and N-R4 is
      *> NEW.
      *>
      *> THE APPEND CONTROL (A-) is the leg that was already correct and
      *> shall stay correct: a reader can only have buffered what
      *> existed, so a record a sibling adds after the reader has
      *> consumed the file is delivered (14.9.51.4 GR12 released it).
      *>
      *> THE KEYED CONTROLS (R-, X-) were already correct for the reason
      *> that names the fix: RELATIVE and INDEXED connectors over one
      *> host path share ONE record store (kb/Work PB143), so a
      *> sibling's REWRITE is visible the instant it happens. 14.9.35.4
      *> GR4 is the same rule for them; only the medium differs.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "pb753f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT FR ASSIGN TO "pb753f.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT FW ASSIGN TO "pb753f.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
           SELECT VS ASSIGN TO "pb753v.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT VR ASSIGN TO "pb753v.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT VW ASSIGN TO "pb753v.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
           SELECT LS ASSIGN TO "pb753l.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT LR ASSIGN TO "pb753l.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT LW ASSIGN TO "pb753l.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
           SELECT NS ASSIGN TO "pb753n.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT NR ASSIGN TO "pb753n.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT NW ASSIGN TO "pb753n.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
           SELECT APS ASSIGN TO "pb753a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT APR ASSIGN TO "pb753a.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT APW ASSIGN TO "pb753a.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
           SELECT RS ASSIGN TO "pb753r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK-S
               FILE STATUS IS ST-S.
           SELECT RR ASSIGN TO "pb753r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK-R
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT RW ASSIGN TO "pb753r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK-W
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
           SELECT XS ASSIGN TO "pb753x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XS-KEY
               FILE STATUS IS ST-S.
           SELECT XR ASSIGN TO "pb753x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XR-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-R.
           SELECT XW ASSIGN TO "pb753x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XW-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-W.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 FS-REC PIC X(4).
       FD FR.
       01 FR-REC PIC X(4).
       FD FW.
       01 FW-REC PIC X(4).
       FD NS.
       01 NS-REC PIC X(4).
       FD NR.
       01 NR-REC PIC X(4).
       FD NW.
       01 NW-REC PIC X(4).
       FD APS.
       01 APS-REC PIC X(4).
       FD APR.
       01 APR-REC PIC X(4).
       FD APW.
       01 APW-REC PIC X(4).
       FD VS RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01 VS-REC PIC X(8).
       FD VR RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01 VR-REC PIC X(8).
       FD VW RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01 VW-REC PIC X(8).
       FD LS.
       01 LS-REC PIC X(3).
       FD LR.
       01 LR-REC PIC X(3).
       FD LW.
       01 LW-REC PIC X(3).
       FD RS.
       01 RS-REC PIC X(4).
       FD RR.
       01 RR-REC PIC X(4).
       FD RW.
       01 RW-REC PIC X(4).
       FD XS.
       01 XS-REC.
          05 XS-KEY PIC X(4).
          05 XS-VAL PIC X(4).
       FD XR.
       01 XR-REC.
          05 XR-KEY PIC X(4).
          05 XR-VAL PIC X(4).
       FD XW.
       01 XW-REC.
          05 XW-KEY PIC X(4).
          05 XW-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST-S PIC XX.
       01 ST-R PIC XX.
       01 ST-W PIC XX.
       01 RK-S PIC 9(4).
       01 RK-R PIC 9(4).
       01 RK-W PIC 9(4).
       01 I    PIC 9(4).
       01 KEYX PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> F
           OPEN OUTPUT FS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 300
             MOVE "OLD " TO FS-REC
             WRITE FS-REC
           END-PERFORM
           CLOSE FS
           OPEN INPUT FR
           READ FR AT END CONTINUE END-READ
           DISPLAY "F-R1=" FR-REC
           OPEN I-O FW
           DISPLAY "F-IO=" ST-W
           READ FW AT END CONTINUE END-READ
           READ FW AT END CONTINUE END-READ
           READ FW AT END CONTINUE END-READ
           MOVE "NEW " TO FW-REC
           REWRITE FW-REC
           DISPLAY "F-RW=" ST-W
           CLOSE FW
           READ FR AT END CONTINUE END-READ
           DISPLAY "F-R2=" FR-REC
           READ FR AT END CONTINUE END-READ
           DISPLAY "F-R3=" FR-REC
           CLOSE FR
      *> V
           OPEN OUTPUT VS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 300
             MOVE "OLD " TO VS-REC
             WRITE VS-REC
           END-PERFORM
           CLOSE VS
           OPEN INPUT VR
           READ VR AT END CONTINUE END-READ
           DISPLAY "V-R1=" VR-REC
           OPEN I-O VW
           DISPLAY "V-IO=" ST-W
           READ VW AT END CONTINUE END-READ
           READ VW AT END CONTINUE END-READ
           READ VW AT END CONTINUE END-READ
           MOVE "NEW " TO VW-REC
           REWRITE VW-REC
           DISPLAY "V-RW=" ST-W
           CLOSE VW
           READ VR AT END CONTINUE END-READ
           DISPLAY "V-R2=" VR-REC
           READ VR AT END CONTINUE END-READ
           DISPLAY "V-R3=" VR-REC
           CLOSE VR
      *> L
           OPEN OUTPUT LS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 300
             MOVE "OLD" TO LS-REC
             WRITE LS-REC
           END-PERFORM
           CLOSE LS
           OPEN INPUT LR
           READ LR AT END CONTINUE END-READ
           DISPLAY "L-R1=" LR-REC
           OPEN I-O LW
           DISPLAY "L-IO=" ST-W
           READ LW AT END CONTINUE END-READ
           READ LW AT END CONTINUE END-READ
           READ LW AT END CONTINUE END-READ
           MOVE "NEW" TO LW-REC
           REWRITE LW-REC
           DISPLAY "L-RW=" ST-W
           CLOSE LW
           READ LR AT END CONTINUE END-READ
           DISPLAY "L-R2=" LR-REC
           READ LR AT END CONTINUE END-READ
           DISPLAY "L-R3=" LR-REC
           CLOSE LR
      *> N
           OPEN OUTPUT NS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 300
             MOVE "OLD " TO NS-REC
             WRITE NS-REC
           END-PERFORM
           CLOSE NS
           OPEN INPUT NR
           READ NR AT END CONTINUE END-READ
           DISPLAY "N-R1=" NR-REC
           OPEN I-O NW
           DISPLAY "N-IO=" ST-W
           READ NR AT END CONTINUE END-READ
           DISPLAY "N-R2=" NR-REC
           READ NW AT END CONTINUE END-READ
           READ NW AT END CONTINUE END-READ
           READ NW AT END CONTINUE END-READ
           READ NW AT END CONTINUE END-READ
           MOVE "NEW " TO NW-REC
           REWRITE NW-REC
           DISPLAY "N-RW=" ST-W
           READ NR AT END CONTINUE END-READ
           DISPLAY "N-R3=" NR-REC
           READ NR AT END CONTINUE END-READ
           DISPLAY "N-R4=" NR-REC
           CLOSE NW
           CLOSE NR
      *> A - the control: a record a sibling ADDS is delivered
           OPEN OUTPUT APS
           MOVE "OLD " TO APS-REC
           WRITE APS-REC
           CLOSE APS
           OPEN INPUT APR
           READ APR AT END CONTINUE END-READ
           DISPLAY "A-R1=" APR-REC
           OPEN EXTEND APW
           MOVE "APPD" TO APW-REC
           WRITE APW-REC
           DISPLAY "A-W=" ST-W
           CLOSE APW
           READ APR AT END CONTINUE END-READ
           DISPLAY "A-R2=" APR-REC
           CLOSE APR
      *> R - RELATIVE, already correct (one shared store)
           OPEN OUTPUT RS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 300
             MOVE "OLD " TO RS-REC
             WRITE RS-REC
           END-PERFORM
           CLOSE RS
           OPEN INPUT RR
           READ RR AT END CONTINUE END-READ
           DISPLAY "R-R1=" RR-REC
           OPEN I-O RW
           READ RW AT END CONTINUE END-READ
           READ RW AT END CONTINUE END-READ
           READ RW AT END CONTINUE END-READ
           MOVE "NEW " TO RW-REC
           REWRITE RW-REC
           DISPLAY "R-RW=" ST-W
           CLOSE RW
           READ RR AT END CONTINUE END-READ
           DISPLAY "R-R2=" RR-REC
           READ RR AT END CONTINUE END-READ
           DISPLAY "R-R3=" RR-REC
           CLOSE RR
      *> X - INDEXED, already correct (one shared store)
           OPEN OUTPUT XS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 300
             MOVE I TO KEYX
             MOVE KEYX TO XS-KEY
             MOVE "OLD " TO XS-VAL
             WRITE XS-REC
           END-PERFORM
           CLOSE XS
           OPEN INPUT XR
           READ XR AT END CONTINUE END-READ
           DISPLAY "X-R1=" XR-REC
           OPEN I-O XW
           READ XW AT END CONTINUE END-READ
           READ XW AT END CONTINUE END-READ
           READ XW AT END CONTINUE END-READ
           MOVE "NEW " TO XW-VAL
           REWRITE XW-REC
           DISPLAY "X-RW=" ST-W
           CLOSE XW
           READ XR AT END CONTINUE END-READ
           DISPLAY "X-R2=" XR-REC
           READ XR AT END CONTINUE END-READ
           DISPLAY "X-R3=" XR-REC
           CLOSE XR
           GOBACK.
END PROGRAM PB753RDC.
*>--- test
*> id: pb1195_keyed_released_record_also_available
*> rules: [GR-14.9.35.4-6, GR-14.9.51.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.51.4 GR4 (WRITE) and §2023:14.9.35.4 GR6 (REWRITE) on the KEYED organizations - the twin of
      *> pb1195_released_record_also_available_out_of_line, which pins the sequential and sort arms.
      *> The released logical record "is also available as a record of other file-names referenced in the same SAME
      *> RECORD AREA clause ..., as well as the file associated with record-name-1" (§2023:14.9.35.4 GR6; §2023:14.9.51.4 GR4).
      *> K1's record is a DYNAMIC LENGTH elementary item (OUT OF LINE, docs/CONFORMANCE.md D-FRA: no window over the
      *> shared character area); K2's is a character record. The area is carried across by a store at each statement.
      *> The contents of the area BEYOND the released record are not defined by these rules, so only the released
      *> bytes are displayed.
      *>   KW1  - WRITE K1-DYN: also available as K2-REC.
      *>   KW2  - WRITE K2-REC: also available as K1-DYN, at the record's own length.
      *>   KRW1 - REWRITE K1-DYN: also available as K2-REC.
      *>   KRW2 - REWRITE K2-REC: also available as K1-DYN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1195KY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT K1 ASSIGN TO "pb1195k1.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK1.
           SELECT K2 ASSIGN TO "pb1195k2.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK2.
       I-O-CONTROL.
           SAME RECORD AREA FOR K1 K2.
       DATA DIVISION.
       FILE SECTION.
       FD  K1.
       01  K1-DYN PIC X DYNAMIC LENGTH.
       FD  K2.
       01  K2-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  RK1 PIC 9.
       01  RK2 PIC 9.
       01  WS-LEN PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT K1.
           MOVE 1 TO RK1.
           MOVE "HELLO" TO K1-DYN.
           WRITE K1-DYN.
           DISPLAY "KW1 " K2-REC (1:5).
           CLOSE K1.
           OPEN OUTPUT K2.
           MOVE 1 TO RK2.
           MOVE "WORLD123" TO K2-REC.
           WRITE K2-REC.
           MOVE FUNCTION LENGTH(K1-DYN) TO WS-LEN.
           DISPLAY "KW2 [" K1-DYN "] " WS-LEN.
           CLOSE K2.
           OPEN I-O K1.
           MOVE 1 TO RK1.
           MOVE "BBBBB" TO K1-DYN.
           REWRITE K1-DYN.
           DISPLAY "KRW1 " K2-REC (1:5).
           OPEN I-O K2.
           MOVE 1 TO RK2.
           MOVE "NEWVALUE" TO K2-REC.
           REWRITE K2-REC.
           DISPLAY "KRW2 [" K1-DYN "]".
           CLOSE K2.
           CLOSE K1.
           GOBACK.
END PROGRAM PB1195KY.
*>--- test
*> id: pb2650_from_literal
*> rules: [GR-14.9.35.4-7, FMT-14.9.32.2, FMT-14.9.35.2, FMT-14.9.51.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2650 -- FROM literal-1 in the FROM phrase of WRITE,
      *> REWRITE and RELEASE, at its introducing edition (COBOL-2002).
      *> The general formats print one phrase for all three statements,
      *> FROM { identifier-1 | literal-1 } (ISO 1989:2023 14.9.51.2,
      *> 14.9.35.2, 14.9.32.2), and each makes it the implicit
      *> "MOVE literal-1 TO record-name-1" followed by the same statement
      *> without FROM: WRITE 14.9.51.4 GR5 a), REWRITE 14.9.35.4 GR7 a),
      *> RELEASE 14.9.32.4 GR4 a). Its negatives are the three
      *> pb2650-*-from-literal-85 cases: X3.23-1985 admits only
      *> identifier-1 after FROM.
      *> DERIVATION (every record PIC X(5); the MOVE to an alphanumeric
      *> receiver aligns left with space fill, 14.6.8.5; a figurative
      *> constant is repeated to the receiver's size, 8.3.3.6.4 GR2):
      *>   WRITE FROM "HELLO", FROM "AB", FROM ALL "XY" writes the
      *>   records HELLO, "AB   ", XYXYX.
      *>   REWRITE FROM "WORLD" replaces record 1; REWRITE FROM SPACE
      *>   replaces record 2 (SPACE is one alphanumeric space,
      *>   14.9.35.4 GR8, space-filled by the MOVE) - read back:
      *>     F=[WORLD]  F=[     ]  F=[XYXYX]
      *>   RELEASE FROM "BRAVO", FROM "AL", FROM ALL "C" releases
      *>   BRAVO, "AL   ", CCCCC; returned in ASCENDING key order
      *>   (A < B < C in every collating sequence):
      *>     S=[AL   ]  S=[BRAVO]  S=[CCCCC]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2650P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb2650p.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT S-F ASSIGN TO "pb2650p.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(5).
       SD  S-F.
       01  S-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-REC PIC X(5).
       01  W-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           WRITE F-REC FROM "HELLO".
           WRITE F-REC FROM "AB".
           WRITE F-REC FROM ALL "XY".
           CLOSE F.
           OPEN I-O F.
           READ F.
           REWRITE F-REC FROM "WORLD".
           READ F.
           REWRITE F-REC FROM SPACE.
           CLOSE F.
           OPEN INPUT F.
           PERFORM 3 TIMES
               READ F
               DISPLAY "F=[" F-REC "]"
           END-PERFORM.
           CLOSE F.
           SORT S-F ON ASCENDING KEY S-REC
               INPUT PROCEDURE IS IP
               OUTPUT PROCEDURE IS OP.
           GOBACK.
       IP.
           RELEASE S-REC FROM "BRAVO".
           RELEASE S-REC FROM "AL".
           RELEASE S-REC FROM ALL "C".
       OP.
           PERFORM UNTIL W-EOF = "Y"
               RETURN S-F INTO W-REC
                   AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "S=[" W-REC "]"
               END-RETURN
           END-PERFORM.
END PROGRAM PB2650P.
*>--- test
*> id: pb5579_rewrite_file_exceptions
*> rules: [GR-14.9.35.4-9, GR-14.9.35.4-16, GR-14.9.35.4-21]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB5579 - the exception paths of REWRITE FILE file-name-1 FROM identifier-1 (I11): the operand IS the implicit record
*> (§2023:14.9.35.4 GR9), so its own byte count decides the status.
*> §2023:14.9.35.4 GR16 "For a record sequential file, if the number of bytes in the data item referenced by identifier-1 ... is
*> not equal to the number of bytes in the record being replaced, the execution of the REWRITE statement is unsuccessful and the
*> I-O status in the rewrite file connector is set to '44'." The sequential file holds 10-byte records: a 3-byte operand gives 44
*> and leaves the record unchanged, a 10-byte operand gives 00.
*> §2023:14.9.35.4 GR21 "If the file does not contain the record specified by the key, the invalid key condition exists" ('23'):
*> REWRITE FILE of relative record 5 of a 2-record file takes its INVALID KEY branch, and a present record takes NOT INVALID KEY.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5579RX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb5579rx.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
    SELECT R ASSIGN TO "pb5579rr.dat" ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM RELATIVE KEY IS RK FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F RECORD CONTAINS 10 CHARACTERS.
FD R RECORD CONTAINS 4 CHARACTERS.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 RK PIC 9 VALUE 0.
01 W3 PIC X(3) VALUE "ABC".
01 W10 PIC X(10) VALUE "ABCDEFGHIJ".
01 W4 PIC X(4) VALUE "WXYZ".
01 BUF PIC X(10).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    WRITE FILE F FROM "0123456789".
    CLOSE F.
    OPEN I-O F.
    READ F INTO BUF.
    REWRITE FILE F FROM W3.
    DISPLAY "RW3 " FS.
    CLOSE F.
    OPEN INPUT F.
    READ F INTO BUF.
    DISPLAY "[" BUF "]".
    CLOSE F.
    OPEN I-O F.
    READ F INTO BUF.
    REWRITE FILE F FROM W10.
    DISPLAY "RW10 " FS.
    CLOSE F.
    OPEN INPUT F.
    READ F INTO BUF.
    DISPLAY "[" BUF "]".
    CLOSE F.
    OPEN OUTPUT R.
    MOVE 1 TO RK.
    WRITE FILE R FROM "AAAA".
    MOVE 2 TO RK.
    WRITE FILE R FROM "BBBB".
    CLOSE R.
    OPEN I-O R.
    MOVE 5 TO RK.
    REWRITE FILE R FROM W4
        INVALID KEY DISPLAY "R5 invalid " FS
        NOT INVALID KEY DISPLAY "R5 rewritten " FS
    END-REWRITE.
    MOVE 2 TO RK.
    REWRITE FILE R FROM W4
        INVALID KEY DISPLAY "R2 invalid " FS
        NOT INVALID KEY DISPLAY "R2 rewritten " FS
    END-REWRITE.
    CLOSE R.
    GOBACK.
END PROGRAM PB5579RX.
*>--- test
*> id: pb347-rewrite-refmod-record
*> rules: [SR-14.9.35.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.35.3 syntax rule 1: "Record-name-1 is the name of a logical record in the
*> file section of the data division and may be qualified."
*> A record-name is a user-defined word (§2023:8.3.2.2.25) and §2023:5.2.4 gives that operand type "User-defined
*> word, including qualification and subscripting if needed" - those two decorations and no other.
*> §2023:8.4.3.3.3 SR5 permits reference modification only "anywhere an identifier referencing a data item
*> of class alphanumeric, boolean, or national is permitted", and its NOTE draws the consequence:
*> "where data-name-n is used in a general format or syntax rule, then reference-modification is not
*> permitted". The printed general format writes record-name-1, not identifier-1.
*> Accepted, REWRITE IO-REC(1:3) replaced the record with a 3-byte slice.
*> §2023:4.2.2 makes the compile-time indication mandatory for "violations of the general formats and the
*> explicit syntax rules of standard COBOL". The rule is written identically in 1985, 2002 and 2014, so
*> there is no edition gate and every edition rejects. COBOL1757 (kb/Work PB347).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB347N6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IOF ASSIGN TO "pb347n6.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IOF.
       01  IO-REC.
           05  IR-KEY   PIC X(3).
           05  IR-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-DUMMY PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O IOF.
           READ IOF AT END CONTINUE END-READ.
           MOVE "AAA" TO IR-KEY.
           MOVE "aaaaa" TO IR-DATA.
           REWRITE IO-REC(1:3).
           CLOSE IOF.
           STOP RUN.
