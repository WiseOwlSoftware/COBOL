      *>--- conformance-case
      *> id: w85_pb7024_close_any_category
      *> rules: [1985-GR-VII.4.2.4-2, 1985-SR-VII.4.3.3-1,
      *>    1985-GR-VII.1.3.5-L2.5]
      *> accept: [85]
      *> requires: [open-reversed-removed-2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024. Each line below holds in every file category
      *> of §1985:VII.4.2.4 GR2 (non-reel/unit, sequential single-
      *> reel/unit, sequential multi-reel/unit), whichever one the
      *> implementor's storage medium puts the files in:
      *>  - Table 1 (§1985:VII.4.2.4 GR3) gives the plain CLOSE the
      *>    action C, "Close File", in all three columns, and the CLOSE
      *>    WITH LOCK the actions C and E, "The file is locked and
      *>    cannot be opened again during this execution of this run
      *>    unit", in all three. Status 07 belongs only to a CLOSE with
      *>    the NO REWIND, REEL/UNIT or FOR REMOVAL phrase on a non-
      *>    reel medium (§1985:VII.1.3.5 GRL2.1d), so both CLOSEs are
      *>    00 and the OPEN INPUT after the plain CLOSE is 00 and reads
      *>    the two records from the start.
      *>  - §1985:VII.4.3.3 SR1 "The REVERSED phrase can only be used
      *>    with sequential files": F2 is sequential, so the phrase is
      *>    legal. Where the medium does not take it the phrase "will
      *>    be ignored" (§1985:VII.4.3.4 GR10); where it does, the file
      *>    is positioned at its end (GR11c). F2 holds one record, so
      *>    either way the OPEN is 00 (07 names no OPEN REVERSED), the
      *>    READ gives ONLY and the next READ is at end, 10.
      *>  - The OPEN after CLOSE WITH LOCK meets "I-O Status = 38. A
      *>    permanent error exists because an OPEN statement is
      *>    attempted on a file previously closed with lock"
      *>    (§1985:VII.1.3.5 GRL2.3e), a condition the values 00 through
      *>    49 specify, so an implementor's 9x cannot stand for it:
      *>    "This condition must not duplicate any condition specified
      *>    by the I-O status values 00 through 49" (§1985:VII.1.3.5
      *>    GRL2.5). The USE procedure shows 38 and ends the run unit
      *>    with STOP RUN, so the implementor's action after a critical
      *>    status (§1985:VII.1.3.5 p3) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "W85CC1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "W85CC2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX VALUE "??".
       01  FS2 PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       U1-P.
           DISPLAY "USE-1 FS=" FS1.
           STOP RUN.
       END DECLARATIVES.
       M SECTION.
       M-1.
           OPEN OUTPUT F1.
           MOVE "AAAA" TO R1.
           WRITE R1.
           MOVE "BBBB" TO R1.
           WRITE R1.
           CLOSE F1.
           DISPLAY "CLOSE-1 FS=" FS1.
           OPEN INPUT F1.
           DISPLAY "OPEN-1 FS=" FS1.
           READ F1 AT END DISPLAY "EOF-1".
           DISPLAY "READ-1 " R1.
           READ F1 AT END DISPLAY "EOF-2".
           DISPLAY "READ-2 " R1.
           READ F1 AT END DISPLAY "EOF-3".
           DISPLAY "READ-3 FS=" FS1.
           OPEN OUTPUT F2.
           MOVE "ONLY" TO R2.
           WRITE R2.
           CLOSE F2.
           OPEN INPUT F2 REVERSED.
           DISPLAY "OPEN-R FS=" FS2.
           READ F2 AT END DISPLAY "EOF-R1".
           DISPLAY "READ-R " R2.
           READ F2 AT END DISPLAY "EOF-R2".
           DISPLAY "READ-R FS=" FS2.
           CLOSE F2.
           CLOSE F1 WITH LOCK.
           DISPLAY "CLOSE-L FS=" FS1.
           OPEN INPUT F1.
           DISPLAY "AFTER-LOCK FS=" FS1.
           STOP RUN.
