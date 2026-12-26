      *>--- conformance-case
      *> id: format_entry_selected_for_each_file
      *> rules: [GR-13.18.24.4-1, GR-13.18.24.4-2,
      *>    2014-GR-13.18.24.3-1, 2014-GR-13.18.24.3-2,
      *>    2002-SR-14.8.47.2-7, 2014-SR-14.9.47.2-7, SR-14.9.51.3-7,
      *>    2002-FMT-13.16.22.1, 2014-FMT-13.18.24.1, FMT-13.18.24.2]
      *> accept: {from: 2002}
      *> requires: [A.4.8, A.4.12, A.4.13]
      *> source-format: fixed
      *>---
      *> §2014:13.18.24.3 GR1: "The FORMAT clause specifies that
      *> external media format is to be used for records written to the
      *> file.", and its note: the data in the record area is visible
      *> "in internal representation." The representation on the medium
      *> is the implementor's (GR10), and an item may be excluded from
      *> being restored (GR11), so no value read back is shown.
      *> LEG 1: O is in a SAME RECORD AREA clause with P, so its record
      *> stays available after the WRITE. It is the internal one.
      *> LEG 2, GR2b: with several record description entries "the
      *> record description entry identified by the SELECT WHEN clause
      *> is selected". The key A selects one, the key Z none, which is
      *> status 45; the USE procedure resumes, so nothing is left to
      *> the implementor.
      *> LEG 3, GR2c: with no entry, each WRITE takes the description
      *> of its own FROM operand: a group, a numeric item, and an
      *> alphanumeric, a boolean and a national literal, and each READ
      *> that of its INTO item. Each is written and there are five
      *> records to read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTENTRY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT O ASSIGN TO "fmtent1.dat" FILE STATUS IS FS.
           SELECT P ASSIGN TO "fmtent2.dat".
           SELECT S ASSIGN TO "fmtent3.dat" FILE STATUS IS FS.
           SELECT N ASSIGN TO "fmtent4.dat" FILE STATUS IS FS.
       I-O-CONTROL.
           SAME RECORD AREA FOR O P.
       DATA DIVISION.
       FILE SECTION.
       FD  O RECORD IS VARYING IN SIZE FROM 1 TO 500 CHARACTERS
           FORMAT CHARACTER NUMERIC DATA.
       01  O-REC.
           05  O-TEXT PIC X(5).
           05  O-NUM  PIC 9(4).
       FD  P.
       01  P-REC PIC X(9).
       FD  S RECORD IS VARYING IN SIZE FROM 1 TO 500 CHARACTERS
           FORMAT CHARACTER DATA.
       01  S-A SELECT WHEN S-IS-A.
           05  S-A-KEY PIC X.
               88  S-IS-A VALUE "A".
           05  S-A-TXT PIC X(3).
       01  S-B SELECT WHEN S-IS-B.
           05  S-B-KEY PIC X.
               88  S-IS-B VALUE "B".
           05  S-B-NUM PIC 9(3).
       FD  N RECORD IS VARYING IN SIZE FROM 1 TO 500 CHARACTERS
           FORMAT BIT CHARACTER NUMERIC DATA.
       WORKING-STORAGE SECTION.
       01  FS      PIC XX.
       01  W-FOUR  PIC X(4).
       01  W-GROUP.
           05  W-TEXT PIC X(3) VALUE "GRP".
           05  W-NUM  PIC 9(4) VALUE 12.
       01  W-ITEM  PIC 9(5) VALUE 77.
       01  W-LIT   PIC X(3).
       01  W-BOOL  PIC 1(3).
       01  W-NAT   PIC N(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S.
       S-USE-P.
           DISPLAY "FAILURE " FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT O
           MOVE "ALPHA" TO O-TEXT
           MOVE 42 TO O-NUM
           WRITE O-REC
           DISPLAY "RECORD AREA " FS " [" O-TEXT "] [" P-REC "]"
           CLOSE O
           OPEN OUTPUT S
           MOVE "Aone" TO W-FOUR
           WRITE FILE S FROM W-FOUR
           DISPLAY "KEY A " FS
           DISPLAY "KEY Z"
           MOVE "Zone" TO W-FOUR
           WRITE FILE S FROM W-FOUR
           CLOSE S
           OPEN OUTPUT N
           WRITE FILE N FROM W-GROUP
           DISPLAY "GROUP " FS
           WRITE FILE N FROM W-ITEM
           DISPLAY "ITEM " FS
           WRITE FILE N FROM "LIT"
           DISPLAY "ALPHANUMERIC " FS
           WRITE FILE N FROM B"101"
           DISPLAY "BOOLEAN " FS
           WRITE FILE N FROM N"AB"
           DISPLAY "NATIONAL " FS
           CLOSE N
           OPEN INPUT N
           READ N INTO W-GROUP AT END DISPLAY "1 LOST" END-READ
           READ N INTO W-ITEM AT END DISPLAY "2 LOST" END-READ
           READ N INTO W-LIT AT END DISPLAY "3 LOST" END-READ
           READ N INTO W-BOOL AT END DISPLAY "4 LOST" END-READ
           READ N INTO W-NAT AT END DISPLAY "5 LOST" END-READ
           DISPLAY "FIFTH " FS
           READ N INTO W-NAT AT END DISPLAY "NO SIXTH" END-READ
           CLOSE N
           STOP RUN.
