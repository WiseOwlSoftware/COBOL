      *>--- conformance-case
      *> id: g85_bf25_05-use-85
      *> rules: [1985-GR-IX.2.7.4-2]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.7.4 GR2: "The data description of data-name-1 as
      *> well as its relative location within a record must be the same
      *> as that used when the file was created." The file is created
      *> with the prime key at positions 3-6; a second file-name that
      *> describes the key the same way at the same place opens (00)
      *> and a random READ finds the record written with that key. What
      *> an OPEN does with a differing key is the implementor's to
      *> validate (§1985:IX.4.4.4 GR8, status 39), so the test pins no
      *> refusal. No status is critical.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688805.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-MAKE ASSIGN TO "g85bf2505.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS MK-KEY
               FILE STATUS IS MK-ST.
           SELECT IX-SAME ASSIGN TO "g85bf2505.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS SM-KEY
               FILE STATUS IS SM-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-MAKE.
       01  MK-REC.
           05 MK-PFX  PIC X(2).
           05 MK-KEY  PIC X(4).
           05 MK-DATA PIC X(14).
       FD  IX-SAME.
       01  SM-REC.
           05 SM-A    PIC X.
           05 SM-B    PIC X.
           05 SM-KEY  PIC X(4).
           05 SM-REST PIC X(14).
       WORKING-STORAGE SECTION.
       01  MK-ST PIC XX.
       01  SM-ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IX-MAKE.
           MOVE "AA" TO MK-PFX.
           MOVE "K001" TO MK-KEY.
           MOVE "ONE" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W1-INVALID".
           DISPLAY "S1-W1=" MK-ST.
           MOVE "BB" TO MK-PFX.
           MOVE "K002" TO MK-KEY.
           MOVE "TWO" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W2-INVALID".
           DISPLAY "S1-W2=" MK-ST.
           MOVE "CC" TO MK-PFX.
           MOVE "K003" TO MK-KEY.
           MOVE "THREE" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W3-INVALID".
           DISPLAY "S1-W3=" MK-ST.
           CLOSE IX-MAKE.
           OPEN INPUT IX-SAME.
           DISPLAY "S2-OPEN=" SM-ST.
           MOVE "K002" TO SM-KEY.
           READ IX-SAME INVALID KEY DISPLAY "S2-INVALID".
           DISPLAY "S2-READ=" SM-ST " [" SM-REC "]".
           CLOSE IX-SAME.
           OPEN INPUT IX-MAKE.
           DISPLAY "S3-OPEN=" MK-ST.
           MOVE "K003" TO MK-KEY.
           READ IX-MAKE INVALID KEY DISPLAY "S3-INVALID".
           DISPLAY "S3-READ=" MK-ST " [" MK-REC "]".
           CLOSE IX-MAKE.
           STOP RUN.
