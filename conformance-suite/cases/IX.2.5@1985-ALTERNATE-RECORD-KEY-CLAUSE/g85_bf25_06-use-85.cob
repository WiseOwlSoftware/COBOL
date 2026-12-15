      *>--- conformance-case
      *> id: g85_bf25_06-use-85
      *> rules: [1985-GR-IX.2.5.4-2]
      *> accept: [85, 2002]
      *> source-format: fixed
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
