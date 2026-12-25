      *>--- conformance-case
      *> id: pb694-read-no-into-relative
      *> rules: [SR-13.4.5.3-3, 2014-SR-13.4.4.2-3, 2002-SR-13.3.4.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb694-read-no-into-relative-control
      *> requires: [A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR3 c, under FORMATS 1 AND 2: when no record
      *> description entries are specified, "an INTO phrase shall be
      *> specified on all READ statements associated with the file."
      *> The file is a relative file (format 2) and the random READ has
      *> no INTO phrase. Fails if only a sequential file is looked at.
      *> kb/Work PB694.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB694N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb694n2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  RLF RECORD CONTAINS 5 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       01  W-IN PIC X(5) VALUE "HELLO".
       01  W-OUT PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RLF
           WRITE FILE RLF FROM W-IN
               INVALID KEY DISPLAY "WRONG: WRITE"
           END-WRITE
           CLOSE RLF
           OPEN INPUT RLF
<<         READ RLF
               INVALID KEY DISPLAY "WRONG: READ"
           END-READ
           CLOSE RLF
           DISPLAY W-OUT
           STOP RUN.
