      *>--- conformance-case
      *> id: g85_bf26_08-use-85
      *> rules: [1985-GR-IX.4.8.4-5, GR-14.9.49.4-6]
      *> accept: {from: 85}
      *> requires: [A.3-32, A.3-34, A.3-36]
      *> source-format: fixed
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
           MOVE "K001" TO B-KEY.
           MOVE "DATA01" TO B-DATA.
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
           MOVE "DATA02" TO C-DATA.
           WRITE C-REC.
           DISPLAY "WR-EXT".
           CLOSE IX-C.
           STOP RUN.
