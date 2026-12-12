      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_4_8_2
      *> rules: [1985-FMT-IX.4.8.2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.8.2 (THE USE STATEMENT). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USETEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IKEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05 IKEY  PIC X.
           05 IDATA PIC X(9).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IFILE.
       ERR-PARA.
           DISPLAY "USE " FS.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "A" TO IKEY.
           MOVE "DATA" TO IDATA.
           WRITE IREC.
           CLOSE IFILE.
           OPEN INPUT IFILE.
           MOVE "B" TO IKEY.
           READ IFILE.
           DISPLAY "AFTER " FS.
           CLOSE IFILE.
           EXIT PROGRAM.
       END PROGRAM USETEST.
      *>--- test
      *> id: g85_bf10_12
      *> rules: [1985-GR-IX.4.8.4-1]
      *> accept: [85]
      *>---
      *> §1985:IX.4.8.4 GR1 - "Declarative procedures may be included in any
      *> COBOL source program irrespective of whether the program contains or is
      *> contained within another program. A declarative is invoked when any of
      *> the conditions described in the USE statement which prefaces the
      *> declarative occurs while the program is being executed. Only a
      *> declarative within the separately compiled program that contains the
      *> statement which caused the qualifying condition is invoked ..."
      *> G85BF1012 (with a declarative) contains G85BF1012I (with its own
      *> declarative); G85BF1012S is a second separately compiled program in the
      *> same source, with its own declarative. Each opens its own indexed
      *> file, reads the one record it wrote (MOVE K001 to the RECORD KEY
      *> first: after WRITE the record area is undefined, §1985:IX.4.9.4 GR2), then causes the invalid key condition (I-O status 23, §1985:IX.1.3.4:
      *> READ of key K002, which does not exist) with no
      *> INVALID KEY phrase (legal because an applicable USE exists).
      *>   MAIN-DECL / INNER-DECL / SEP-DECL 23 : each program's own
      *>     declarative runs for its own statement, in the containing program,
      *>     the contained one and the separately compiled one.
      *>   ... RESUMED : control returns to the next executable statement
      *>     after the input-output statement (§1985:IX.4.8.4 GR6: 23 is not a
      *>     critical status, which only 3x and 4x are).
      *> The CALLer's USE ... ON INPUT would qualify for G85BF1012S's input file
      *> too, were declaratives not confined to their own separately compiled
      *> program; it must not run for that file (SEP-DECL alone, once).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1012.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MF ASSIGN TO "bf1012m.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS MF-K
               FILE STATUS IS MF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  MF
           LABEL RECORDS ARE STANDARD.
       01  MF-REC.
           05  MF-K             PIC X(4).
           05  MF-V             PIC X(4).
       WORKING-STORAGE SECTION.
       01  MF-ST                  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       M-D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       M-D-P.
           DISPLAY "MAIN-DECL " MF-ST.
       END DECLARATIVES.
       M-MAIN SECTION.
       M-1.
           OPEN OUTPUT MF.
           MOVE "K001" TO MF-K.
           MOVE "M001DATA" TO MF-V.
           WRITE MF-REC INVALID KEY DISPLAY "W-ERR".
           CLOSE MF.
           OPEN INPUT MF.
           MOVE "K001" TO MF-K.
           READ MF.
           DISPLAY "MAIN READ " MF-V.
           MOVE "K002" TO MF-K.
           READ MF.
           DISPLAY "MAIN RESUMED".
           CLOSE MF.
           CALL "G85BF1012I".
           CALL "G85BF1012S".
           DISPLAY "MAIN END".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1012I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "bf1012i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IF1-K
               FILE STATUS IS IF1-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IF1
           LABEL RECORDS ARE STANDARD.
       01  IF1-REC.
           05  IF1-K            PIC X(4).
           05  IF1-V            PIC X(4).
       WORKING-STORAGE SECTION.
       01  IF1-ST                 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       I-D SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IF1.
       I-D-P.
           DISPLAY "INNER-DECL " IF1-ST.
       END DECLARATIVES.
       I-MAIN SECTION.
       I-1.
           OPEN OUTPUT IF1.
           MOVE "K001" TO IF1-K.
           MOVE "I001DATA" TO IF1-V.
           WRITE IF1-REC INVALID KEY DISPLAY "W-ERR".
           CLOSE IF1.
           OPEN INPUT IF1.
           MOVE "K001" TO IF1-K.
           READ IF1.
           DISPLAY "INNER READ " IF1-V.
           MOVE "K002" TO IF1-K.
           READ IF1.
           DISPLAY "INNER RESUMED".
           CLOSE IF1.
           EXIT PROGRAM.
       END PROGRAM G85BF1012I.
       END PROGRAM G85BF1012.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1012S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "bf1012s.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS SF-K
               FILE STATUS IS SF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF
           LABEL RECORDS ARE STANDARD.
       01  SF-REC.
           05  SF-K             PIC X(4).
           05  SF-V             PIC X(4).
       WORKING-STORAGE SECTION.
       01  SF-ST                  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-D SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       S-D-P.
           DISPLAY "SEP-DECL " SF-ST.
       END DECLARATIVES.
       S-MAIN SECTION.
       S-1.
           OPEN OUTPUT SF.
           MOVE "K001" TO SF-K.
           MOVE "S001DATA" TO SF-V.
           WRITE SF-REC INVALID KEY DISPLAY "W-ERR".
           CLOSE SF.
           OPEN INPUT SF.
           MOVE "K001" TO SF-K.
           READ SF.
           DISPLAY "SEP READ " SF-V.
           MOVE "K002" TO SF-K.
           READ SF.
           DISPLAY "SEP RESUMED".
           CLOSE SF.
           EXIT PROGRAM.
       END PROGRAM G85BF1012S.
      *>--- test
      *> id: 1985-GR-IX_4_8_4-2
      *> rules: [1985-GR-IX.4.8.4-2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.8.4 GR2: "Within a declarative procedure, there
      *> must be no reference to any nondeclarative procedures." The
      *> legal form: the USE procedure references only declarative
      *> procedures (a PERFORM of IX-ERR-NOTE and a GO TO IX-ERR-END).
      *> The second READ finds no next record (I-O status 10,
      *> §1985:IX.1.3.4) and has no AT END phrase, so the USE procedure
      *> runs (GR5), and control returns to the DISPLAY after the READ
      *> (GR6). WiseOwl warns (COBOL2375) on the violating form, a
      *> reference to a nondeclarative procedure (docs/CONFORMANCE.md
      *> D-DECLREF; kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DREFIX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "drefix.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS IX-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05  IX-KEY  PIC X(4).
           05  IX-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01  IX-STATUS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       IX-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " IX-STATUS.
           PERFORM IX-ERR-NOTE.
           GO TO IX-ERR-END.
       IX-ERR-NOTE.
           DISPLAY "DECLARATIVE PARAGRAPH PERFORMED".
       IX-ERR-SKIPPED.
           DISPLAY "GO TO DID NOT TRANSFER".
       IX-ERR-END.
           EXIT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "DATA" TO IX-DATA.
           WRITE IX-REC.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE.
           DISPLAY "READ 1 STATUS " IX-STATUS " " IX-REC.
           READ IX-FILE.
           DISPLAY "READ 2 STATUS " IX-STATUS.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM DREFIX.
      *>--- test
      *> id: 1985-GR-IX_4_8_4-2-nondeclarative-reference
      *> rules: [1985-GR-IX.4.8.4-2]
      *> flag: {kind: syntax, at: [85], why: "the reference to a nondeclarative procedure is found from the names of the program alone"}
      *> control: 1985-GR-IX_4_8_4-2
      *> portable: unverified
      *>---
      *> §1985:IX.4.8.4 GR2: "Within a declarative procedure, there must be no
      *> reference to any nondeclarative procedures." The line whose
      *> sequence number area reads << PERFORMs P-1, a procedure of the
      *> nondeclarative part: the violation. Its control 1985-GR-IX_4_8_4-2
      *> performs a declarative paragraph there. WiseOwl compiles it and
      *> warns (COBOL2375, docs/CONFORMANCE.md D-DECLREF; kb/Work PB4995,
      *> PB5461).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DREFIXF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "drefix.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS IX-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05  IX-KEY  PIC X(4).
           05  IX-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01  IX-STATUS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       IX-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " IX-STATUS.
<<         PERFORM P-1.
           GO TO IX-ERR-END.
       IX-ERR-NOTE.
           DISPLAY "DECLARATIVE PARAGRAPH PERFORMED".
       IX-ERR-SKIPPED.
           DISPLAY "GO TO DID NOT TRANSFER".
       IX-ERR-END.
           EXIT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "DATA" TO IX-DATA.
           WRITE IX-REC.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE.
           DISPLAY "READ 1 STATUS " IX-STATUS " " IX-REC.
           READ IX-FILE.
           DISPLAY "READ 2 STATUS " IX-STATUS.
           CLOSE IX-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_bf26_08
      *> rules: [1985-GR-IX.4.8.4-5]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.8.4 GR5 - which USE procedure runs for an indexed
      *> file. a: IX-A is named, so its failed OPEN INPUT (35) runs
      *> USE-FILE and not USE-INPUT (the "except those files" clause
      *> of b). e: OPEN EXTEND of an absent file runs USE-EXTEND. c: a
      *> duplicate WRITE with no INVALID KEY on a file open OUTPUT runs
      *> USE-OUTPUT; with INVALID KEY that phrase takes precedence and
      *> no USE runs. b: on a file open INPUT the AT END phrase takes
      *> precedence (AT-END 10, no USE) and a random READ of an absent
      *> key with no INVALID KEY runs USE-INPUT. d: the same READ on a
      *> file open I-O runs USE-I-O. Each leg fails if the wrong
      *> procedure, or any procedure where a phrase takes precedence,
      *> displays its name. WiseOwl COBOL continues after a critical
      *> 35 (docs/conformance/3.5, kb/Work PB5591).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2608.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-A ASSIGN TO "bf2608a.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS A-KEY
               FILE STATUS IS FS-A.
           SELECT IX-B ASSIGN TO "bf2608b.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS B-KEY
               FILE STATUS IS FS-B.
           SELECT IX-C ASSIGN TO "bf2608c.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS C-KEY
               FILE STATUS IS FS-C.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-A.
       01  A-REC.
           05  A-KEY  PIC X(4).
           05  A-DATA PIC X(6).
       FD  IX-B.
       01  B-REC.
           05  B-KEY  PIC X(4).
           05  B-DATA PIC X(6).
       FD  IX-C.
       01  C-REC.
           05  C-KEY  PIC X(4).
           05  C-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  FS-A PIC XX VALUE "??".
       01  FS-B PIC XX VALUE "??".
       01  FS-C PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FILE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-A.
       D-FILE-1.
           DISPLAY "USE-FILE".
       D-IN SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D-IN-1.
           DISPLAY "USE-INPUT".
       D-OUT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
       D-OUT-1.
           DISPLAY "USE-OUTPUT".
       D-IO SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON I-O.
       D-IO-1.
           DISPLAY "USE-I-O".
       D-EXT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       D-EXT-1.
           DISPLAY "USE-EXTEND".
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN INPUT IX-A.
           DISPLAY "OPEN-A " FS-A.
           OPEN EXTEND IX-C.
           DISPLAY "OPEN-C " FS-C.
           OPEN OUTPUT IX-B.
           MOVE "K001" TO B-KEY.
           MOVE "DATA01" TO B-DATA.
           WRITE B-REC.
           DISPLAY "WR-1 " FS-B.
           WRITE B-REC.
           DISPLAY "WR-DUP " FS-B.
           WRITE B-REC
               INVALID KEY DISPLAY "WR-INVALID-KEY " FS-B.
           CLOSE IX-B.
           OPEN INPUT IX-B.
           READ IX-B NEXT RECORD
               AT END DISPLAY "AT-END-1 " FS-B.
           DISPLAY "READ-NEXT " B-KEY.
           READ IX-B NEXT RECORD
               AT END DISPLAY "AT-END " FS-B.
           MOVE "K009" TO B-KEY.
           READ IX-B.
           DISPLAY "RD-MISS " FS-B.
           CLOSE IX-B.
           OPEN I-O IX-B.
           MOVE "K009" TO B-KEY.
           READ IX-B.
           DISPLAY "RD-IO-MISS " FS-B.
           CLOSE IX-B.
           EXIT PROGRAM.
       END PROGRAM G85BF2608.
      *>--- test
      *> id: g85_bf26_08-use-85
      *> rules: [1985-GR-IX.4.8.4-5]
      *> accept: [85]
      *>---
      *> §1985:IX.4.8.4 GR5: "If INPUT is specified, the associated
      *> procedure is executed when the condition described in the USE
      *> statement occurs for any file open in the input mode or in the
      *> process of being opened in the input mode, except those files
      *> referenced by file-name-1 in another USE statement specifying
      *> the same condition." A file named in a USE statement runs its
      *> own procedure (USE-FILE) and not the INPUT one; any other file
      *> runs the procedure of the mode it is open in: OUTPUT for a
      *> duplicate key (22), INPUT and I-O for a READ of an absent key
      *> (23), EXTEND for a key already present (an invalid key
      *> condition whose value, 21 or 22, the implementor picks, so it
      *> is not shown). No status is critical.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688824.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-A ASSIGN TO "PB688824A.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS A-KEY
               FILE STATUS IS FS-A.
           SELECT IX-B ASSIGN TO "PB688824B.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS B-KEY
               FILE STATUS IS FS-B.
           SELECT IX-C ASSIGN TO "PB688824C.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS C-KEY
               FILE STATUS IS FS-C.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-A.
       01  A-REC.
           05  A-KEY  PIC X(4).
           05  A-DATA PIC X(6).
       FD  IX-B.
       01  B-REC.
           05  B-KEY  PIC X(4).
           05  B-DATA PIC X(6).
       FD  IX-C.
       01  C-REC.
           05  C-KEY  PIC X(4).
           05  C-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  FS-A PIC XX VALUE "??".
       01  FS-B PIC XX VALUE "??".
       01  FS-C PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FILE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-A.
       D-FILE-1.
           DISPLAY "USE-FILE".
       D-IN SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D-IN-1.
           DISPLAY "USE-INPUT".
       D-OUT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
       D-OUT-1.
           DISPLAY "USE-OUTPUT".
       D-IO SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON I-O.
       D-IO-1.
           DISPLAY "USE-I-O".
       D-EXT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       D-EXT-1.
           DISPLAY "USE-EXTEND".
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT IX-A.
           MOVE "K001" TO A-KEY.
           MOVE "DATA01" TO A-DATA.
           WRITE A-REC.
           CLOSE IX-A.
           OPEN INPUT IX-A.
           MOVE "K009" TO A-KEY.
           READ IX-A.
           DISPLAY "RD-A " FS-A.
           CLOSE IX-A.
           OPEN OUTPUT IX-B.
           MOVE "K001" TO B-KEY.
           MOVE "DATA01" TO B-DATA.
           WRITE B-REC.
           WRITE B-REC.
           DISPLAY "WR-DUP " FS-B.
           CLOSE IX-B.
           OPEN INPUT IX-B.
           MOVE "K009" TO B-KEY.
           READ IX-B.
           DISPLAY "RD-MISS " FS-B.
           CLOSE IX-B.
           OPEN I-O IX-B.
           MOVE "K009" TO B-KEY.
           READ IX-B.
           DISPLAY "RD-IO-MISS " FS-B.
           CLOSE IX-B.
           OPEN OUTPUT IX-C.
           MOVE "K002" TO C-KEY.
           MOVE "DATA02" TO C-DATA.
           WRITE C-REC.
           CLOSE IX-C.
           OPEN EXTEND IX-C.
           MOVE "K002" TO C-KEY.
           WRITE C-REC.
           DISPLAY "WR-EXT".
           CLOSE IX-C.
           EXIT PROGRAM.
       END PROGRAM PB688824.
