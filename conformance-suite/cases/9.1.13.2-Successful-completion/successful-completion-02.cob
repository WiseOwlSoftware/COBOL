      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1515-io-warning-07-below-2023
      *> rules: [GR-9.1.13.2-6, GR-7.3.25.4-4]
      *> portable: unverified
      *>---
      *> kb/Work PB1515 - the edition floor of the positive golden
      *> 2023/pb1515_io_warning_07_raises_ec: I-O status '07' is a
      *> successful completion with a nonzero status, the exception
      *> condition EC-I-O-WARNING (ISO 9.1.13.1), and EC-I-O-WARNING is
      *> new in COBOL-2023 (Annex E.3.3 item 18), so enabling it by
      *> >>TURN at 2002 or 2014 is COBOL0878, never a silent no-op:
      *> before 2023 the '07' of the OPEN below raised nothing a
      *> program could handle. (At --std 85 the >>TURN directive itself
      *> is refused first, COBOL0900.)
       >>TURN EC-I-O-WARNING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1515NG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1515ng.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       WARN SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-WARNING.
       WARN-P.
           DISPLAY "UNREACHABLE".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F WITH NO REWIND
           CLOSE F
           STOP RUN.
      *>--- test
      *> id: pb1515_io_status_07_keyed_organizations
      *> rules: [GR-9.1.13.2-6, GR-9.1.13.2-1, GR-9.1.13.4-1, GR-9.1.13.6-5, GR-14.9.49.4-6]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1515KO.
      *> kb/Work PB1515. THE RELATIVE AND INDEXED ARM OF THE SAME
      *> RULE AS pb1515_io_status_07_open_close_only. ISO 9.1.13.2
      *> item 6 gives '07' to an OPEN or CLOSE with a NO REWIND,
      *> REEL/UNIT or FOR REMOVAL phrase, and Annex E.2 item 16 says
      *> the setting "is now restricted to the execution of the OPEN
      *> and CLOSE statements"; the format of the OPEN and CLOSE
      *> phrases admits them for files of sequential organization only
      *> (14.9.6.3 SR1, 14.9.27.3 SR5), so a relative or indexed file
      *> has no statement that can answer '07' at any edition
      *> (docs/CONFORMANCE.md section 3). Every statement a keyed file
      *> accepts therefore answers its own status, on the success path
      *> and on each failure path. A line shows the status each
      *> statement leaves and how often the Format 1 USE declarative
      *> has run: it runs "upon the unsuccessful execution of an
      *> input-output operation unless an AT END or INVALID KEY phrase
      *> takes precedence" (14.9.49.4 GR6), so a failure that names its
      *> phrase does not run it.
      *> EXPECTED VALUES, EACH FROM ITS RULE (9.1.13.x item):
      *>   OPEN INPUT of an absent file that is not optional: 35
      *>   (9.1.13.6 item 5), the declarative runs. OPEN OUTPUT creates
      *>   the file: 00 (9.1.13.2 item 1). A WRITE of a new key: 00.
      *>   A WRITE whose key exists: 22 (9.1.13.5 item 2 a, b) and its
      *>   INVALID KEY imperative runs; without the phrase the
      *>   declarative runs instead. A random READ or a START of a key
      *>   that does not exist: 23 (item 3 a, c). A REWRITE and a
      *>   DELETE of an existing record: 00. A READ NEXT past the last
      *>   record: 10 (9.1.13.4 item 1 a) and its AT END imperative
      *>   runs. A plain CLOSE: 00.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "pb1515kr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-RK
               FILE STATUS IS WS-R.
           SELECT I ASSIGN TO "pb1515ki.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS I-KEY
               FILE STATUS IS WS-I.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 R-REC PIC X(4).
       FD I.
       01 I-REC.
           05 I-KEY PIC XX.
           05 I-DATA PIC XX.
       WORKING-STORAGE SECTION.
       01 WS-R PIC XX.
       01 WS-I PIC XX.
       01 WS-RK PIC 9.
       01 WS-USE PIC 9 VALUE 0.
       01  WS-USE-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON R I.
       IO-ERR-P.
           ADD 1 TO WS-USE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN INPUT R
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-ABSENT=" WS-R " USE=" WS-USE-E
           OPEN INPUT I
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-ABSENT=" WS-I " USE=" WS-USE-E
           OPEN OUTPUT R
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-OUT=" WS-R " USE=" WS-USE-E
           OPEN OUTPUT I
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-OUT=" WS-I " USE=" WS-USE-E
           MOVE 1 TO WS-RK
           MOVE "R001" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-W1 INVALID KEY RAN"
           END-WRITE
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-W1=" WS-R " USE=" WS-USE-E
           MOVE 2 TO WS-RK
           MOVE "R002" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-W2 INVALID KEY RAN"
           END-WRITE
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-W2=" WS-R " USE=" WS-USE-E
           WRITE R-REC INVALID KEY DISPLAY "R-W3 INVALID KEY RAN"
           END-WRITE
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-W3=" WS-R " USE=" WS-USE-E
           WRITE R-REC
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-W4=" WS-R " USE=" WS-USE-E
           MOVE "K1A1" TO I-REC
           WRITE I-REC INVALID KEY DISPLAY "I-W1 INVALID KEY RAN"
           END-WRITE
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-W1=" WS-I " USE=" WS-USE-E
           MOVE "K2B2" TO I-REC
           WRITE I-REC INVALID KEY DISPLAY "I-W2 INVALID KEY RAN"
           END-WRITE
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-W2=" WS-I " USE=" WS-USE-E
           WRITE I-REC INVALID KEY DISPLAY "I-W3 INVALID KEY RAN"
           END-WRITE
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-W3=" WS-I " USE=" WS-USE-E
           WRITE I-REC
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-W4=" WS-I " USE=" WS-USE-E
           CLOSE R
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-CLOSE=" WS-R " USE=" WS-USE-E
           CLOSE I
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-CLOSE=" WS-I " USE=" WS-USE-E
           OPEN I-O R
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-IO=" WS-R " USE=" WS-USE-E
           OPEN I-O I
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-IO=" WS-I " USE=" WS-USE-E
           MOVE 2 TO WS-RK
           READ R INVALID KEY DISPLAY "R-R1 INVALID KEY RAN" END-READ
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-R1=" WS-R " " R-REC " USE=" WS-USE-E
           MOVE "R2RW" TO R-REC
           REWRITE R-REC INVALID KEY DISPLAY "R-RW INVALID KEY RAN"
           END-REWRITE
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-RW=" WS-R " USE=" WS-USE-E
           MOVE 9 TO WS-RK
           READ R INVALID KEY DISPLAY "R-R2 INVALID KEY RAN" END-READ
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-R2=" WS-R " USE=" WS-USE-E
           READ R
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-R3=" WS-R " USE=" WS-USE-E
           START R KEY IS EQUAL TO WS-RK
               INVALID KEY DISPLAY "R-ST INVALID KEY RAN"
           END-START
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-ST=" WS-R " USE=" WS-USE-E
           MOVE 1 TO WS-RK
           DELETE R RECORD INVALID KEY DISPLAY "R-DEL INVALID KEY RAN"
           END-DELETE
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-DEL=" WS-R " USE=" WS-USE-E
           MOVE "K2" TO I-KEY
           READ I INVALID KEY DISPLAY "I-R1 INVALID KEY RAN" END-READ
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-R1=" WS-I " " I-REC " USE=" WS-USE-E
           MOVE "K2X2" TO I-REC
           REWRITE I-REC INVALID KEY DISPLAY "I-RW INVALID KEY RAN"
           END-REWRITE
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-RW=" WS-I " USE=" WS-USE-E
           MOVE "K9" TO I-KEY
           READ I INVALID KEY DISPLAY "I-R2 INVALID KEY RAN" END-READ
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-R2=" WS-I " USE=" WS-USE-E
           READ I
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-R3=" WS-I " USE=" WS-USE-E
           START I KEY IS EQUAL TO I-KEY
               INVALID KEY DISPLAY "I-ST INVALID KEY RAN"
           END-START
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-ST=" WS-I " USE=" WS-USE-E
           MOVE "K1" TO I-KEY
           DELETE I RECORD INVALID KEY DISPLAY "I-DEL INVALID KEY RAN"
           END-DELETE
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-DEL=" WS-I " USE=" WS-USE-E
           CLOSE R
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-CLOSE2=" WS-R " USE=" WS-USE-E
           CLOSE I
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-CLOSE2=" WS-I " USE=" WS-USE-E
           OPEN INPUT R
           OPEN INPUT I
           READ R NEXT AT END DISPLAY "R-N1 AT END RAN" END-READ
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-N1=" WS-R " " R-REC " USE=" WS-USE-E
           READ R NEXT AT END DISPLAY "R-N2 AT END RAN" END-READ
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R-N2=" WS-R " USE=" WS-USE-E
           READ I NEXT AT END DISPLAY "I-N1 AT END RAN" END-READ
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-N1=" WS-I " " I-REC " USE=" WS-USE-E
           READ I NEXT AT END DISPLAY "I-N2 AT END RAN" END-READ
           MOVE WS-USE TO WS-USE-E
           DISPLAY "I-N2=" WS-I " USE=" WS-USE-E
           CLOSE R
           CLOSE I
           MOVE WS-USE TO WS-USE-E
           DISPLAY "END=" WS-R WS-I " USE=" WS-USE-E
           EXIT PROGRAM.
       END PROGRAM PB1515KO.
      *>--- test
      *> id: pb141_close_forms
      *> rules: [GR-9.1.13.2-6, SR-14.9.6.3-2, GR-14.9.6.4-2, GR-14.9.6.4-3, GR-14.9.6.4-4, FMT-14.9.6.2, DOC-A.1-24, 1985-GR-VII.4.2.4-2, 1985-GR-VIII.4.2.4-3, 1985-GR-IX.4.2.4-3, 1985-GR-XIII.4.2.4-2, 1985-GR-XIII.4.2.4-4, 1985-GR-XIII.4.2.4-6, 1985-GR-XIII.4.5.4-8]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The run unit's status reading
      *> (wiseowl/status-reads/85.json) is `continues`: the program
      *> goes on past a critical I-O status (42 on pb141cf.dat), and
      *> its expected lines hold only where the run unit does. "Certain
      *> classes of I-O status values indicate critical error
      *> conditions" and "the implementor determines what action is
      *> taken after the execution of any applicable USE AFTER STANDARD
      *> EXCEPTION procedure" (§1985:VII.1.3.5; §1985:C.2 item 43), so
      *> no portable program observes those lines. The test stays out
      *> of the portable suite and WiseOwl alone runs it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB141CF.
      *> kb/Work PB141 - ISO 14.9.6.4 Table 14, Non-unit column, derived
      *> per cell: CLOSE REEL / UNIT [FOR REMOVAL] = symbol e (successful,
      *> file REMAINS OPEN, FPI unchanged, status '07', no other action);
      *> CLOSE WITH NO REWIND = c,g (the file IS closed and the status is
      *> '07' - symbol g: executed as if no optional phrase were present,
      *> status 07). 9.1.13.2 item 6 names all three phrases. The old
      *> BindClose folded NO REWIND into a plain CLOSE ('00'), and REEL
      *> and UNIT FOR REMOVAL prove byte-identical behavior (SR2).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb141cf.dat"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT S
           MOVE "DATA0001" TO S-REC
           WRITE S-REC
           CLOSE S REEL
           DISPLAY "REEL=" WS-ST
           CLOSE S UNIT FOR REMOVAL
           DISPLAY "UNITR=" WS-ST
           CLOSE S WITH NO REWIND
           DISPLAY "NOREW=" WS-ST
           CLOSE S
           DISPLAY "CLOSED=" WS-ST
           OPEN INPUT S
           DISPLAY "REOPEN=" WS-ST
           READ S AT END CONTINUE END-READ
           DISPLAY "READ=" WS-ST " REC=" S-REC
           CLOSE S
           EXIT PROGRAM.
       END PROGRAM PB141CF.
      *>--- test
      *> id: pb329_line_sequential_charset_2023
      *> rules: [GR-9.1.13.2-7, GR-9.1.13.10-1, GR-12.4.5.10.3-2, GR-14.9.30.4-1, GR-14.9.30.4-16, GR-14.9.51.4-23, FMT-12.4.5.10.2, DOC-A.1-115]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB329 - THE IMPLEMENTOR-DEFINED LINE SEQUENTIAL
      *> CHARACTER SET (Annex A.1 item 115, required + documented;
      *> the determination is docs/CONFORMANCE.md DOC-A.1-115: the
      *> set is every character whose code point is U+0020 or above).
      *> ONE set, three rules, and this golden walks all three plus
      *> the boundary:
      *>
      *>   14.9.30.4 GR16 - "If the execution of the READ statement is
      *>   successful but the record area contains one or more
      *>   characters not in the implementor-defined character set for
      *>   a line sequential file, the I-O status in the read file
      *>   connector is set to '09'." (9.1.13.2 item 7 says the same
      *>   from the status side.)  R1 below.
      *>
      *>   14.9.51.4 GR23 - "For a line sequential file, if the record
      *>   area contains one or more characters that are not in the
      *>   implementor-defined character set defined for a line
      *>   sequential file, the execution of the WRITE statement is
      *>   unsuccessful and the I-O status in the write file connector
      *>   is set to '71'."  W2 below.
      *>
      *>   14.9.35.4 GR17 d) - the same sentence for REWRITE.  X2.
      *>
      *>   9.1.13.10 item 1 adds that after a '71' "the write or
      *>   rewrite operation was unsuccessful and the record area
      *>   remains unchanged" - proved by re-reading the file and
      *>   finding only the records the successful writes released.
      *>
      *> HOW A BAD CHARACTER GETS ONTO THE MEDIUM AT ALL: all three
      *> rules are organization-scoped ("for a line sequential file"),
      *> so a RECORD sequential connector carries no such rule and its
      *> print stream frames the record with CR/LF. Writing an extract
      *> or print file and reading it back under a different
      *> description is exactly the idiom 9.1.13.2's warning statuses
      *> exist for.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB329L23.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEEDF ASSIGN TO "pb329l23.dat"
              ORGANIZATION IS SEQUENTIAL
              FILE STATUS IS SEED-ST.
           SELECT LINF ASSIGN TO "pb329l23.dat"
              ORGANIZATION IS LINE SEQUENTIAL
              FILE STATUS IS LIN-ST.
           SELECT OUTF ASSIGN TO "pb329l23w.dat"
              ORGANIZATION IS LINE SEQUENTIAL
              FILE STATUS IS OUT-ST.
       DATA DIVISION.
       FILE SECTION.
       FD SEEDF.
       01 S-REC PIC X(7).
       FD LINF.
       01 L-REC PIC X(7).
       FD OUTF.
       01 O-REC PIC X(7).
       WORKING-STORAGE SECTION.
       01 SEED-ST PIC XX.
       01 LIN-ST PIC XX.
       01 OUT-ST PIC XX.
       01 W-ORD PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
      *> ---- A. seed one line holding U+0000 and one holding only
      *>         members of the set, through the record sequential
      *>         print stream (no GR23 there).
           OPEN OUTPUT SEEDF.
           MOVE "AB CD" TO S-REC.
           MOVE LOW-VALUE TO S-REC(3:1).
           WRITE S-REC BEFORE ADVANCING 1 LINE.
           MOVE "EFGHI" TO S-REC.
           WRITE S-REC BEFORE ADVANCING 1 LINE.
           CLOSE SEEDF.
      *> ---- B. READ it back LINE SEQUENTIAL: GR16.
           OPEN INPUT LINF.
           READ LINF AT END DISPLAY "EOF1".
           DISPLAY "R1=" LIN-ST.
           MOVE FUNCTION ORD(L-REC(3:1)) TO W-ORD.
           DISPLAY "R1ORD3=" W-ORD.
           READ LINF AT END DISPLAY "EOF2".
           DISPLAY "R2=" LIN-ST "[" L-REC "]".
           CLOSE LINF.
      *> ---- C. WRITE: GR23, and the medium left unchanged.
           OPEN OUTPUT OUTF.
           MOVE "JKLMNOP" TO O-REC.
           WRITE O-REC.
           DISPLAY "W1=" OUT-ST.
           MOVE LOW-VALUE TO O-REC(3:1).
           WRITE O-REC.
           DISPLAY "W2=" OUT-ST.
           MOVE "UVWXYZA" TO O-REC.
           WRITE O-REC.
           DISPLAY "W3=" OUT-ST.
           CLOSE OUTF.
      *> ---- D. REWRITE: GR17 d) reaches the SAME set. The lines are
      *>         written full-width (7 non-space characters): GR17 b)
      *>         compares O-REC's 7 bytes with the line being replaced,
      *>         and a line WRITE trimmed of trailing spaces (GR21) is
      *>         shorter, so its REWRITE would be '44' (kb/Work PB1168).
           OPEN I-O OUTF.
           READ OUTF AT END DISPLAY "EOF3".
           DISPLAY "R3=" OUT-ST "[" O-REC "]".
           MOVE "PQRSTUV" TO O-REC.
           REWRITE O-REC.
           DISPLAY "X1=" OUT-ST.
           READ OUTF AT END DISPLAY "EOF4".
           DISPLAY "R4=" OUT-ST "[" O-REC "]".
           MOVE LOW-VALUE TO O-REC(2:1).
           REWRITE O-REC.
           DISPLAY "X2=" OUT-ST.
           CLOSE OUTF.
      *> ---- E. the file holds exactly the two records the successful
      *>         writes released, the first of them rewritten.
           OPEN INPUT OUTF.
           READ OUTF AT END DISPLAY "EOF5".
           DISPLAY "F1=" OUT-ST "[" O-REC "]".
           READ OUTF AT END DISPLAY "EOF6".
           DISPLAY "F2=" OUT-ST "[" O-REC "]".
           READ OUTF AT END DISPLAY "F3=EOF".
           CLOSE OUTF.
      *> ---- F. the boundary. SPACE (U+0020) is the LOWEST member;
      *>         DEL (U+007F) and the Latin-1 supplement are members
      *>         too, so an ordinary 8-bit text file never reports 09.
      *>         (The U+00FF character is written as the literal "ÿ":
      *>         the hexadecimal X"FF" is the byte 0xFF, U+FFFF, kb/Work
      *>         PB2919.)
           OPEN OUTPUT OUTF.
           MOVE "A B" TO O-REC.
           MOVE X"7F" TO O-REC(4:1).
           MOVE "ÿ" TO O-REC(5:1).
           MOVE "Z" TO O-REC(6:1).
           WRITE O-REC.
           DISPLAY "B1=" OUT-ST.
           CLOSE OUTF.
           OPEN INPUT OUTF.
           READ OUTF AT END DISPLAY "EOF7".
           DISPLAY "B2=" OUT-ST.
           MOVE FUNCTION ORD(O-REC(4:1)) TO W-ORD.
           DISPLAY "B2ORD4=" W-ORD.
           MOVE FUNCTION ORD(O-REC(5:1)) TO W-ORD.
           DISPLAY "B2ORD5=" W-ORD.
           CLOSE OUTF.
           GOBACK.
       END PROGRAM PB329L23.
