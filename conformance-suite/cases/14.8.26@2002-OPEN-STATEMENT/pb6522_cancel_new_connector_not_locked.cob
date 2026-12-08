      *>--- conformance-case
      *> id: pb6522_cancel_new_connector_not_locked
      *> rules: [2002-GR-14.8.26.3-24, 2002-GR-14.8.5.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6522 -- from COBOL-2002 a CLOSE WITH LOCK locks the
      *> FILE CONNECTOR: §2002:14.8.26.3 GR24 "If the file connector
      *> referenced by file-name-1 is locked by a previously-executed
      *> CLOSE statement with the LOCK phrase, the execution of the OPEN
      *> statement is unsuccessful" (status 38). A CANCELed program
      *> called again "is in its initial state" (§2002:14.8.5.3 GR3),
      *> and "The initial state of a file connector is that it is not
      *> in an open mode" (§2002:8.6.3): its connectors are NEW ones,
      *> which no CLOSE locked. So the second activation of PB6522S
      *> opens both files again with 00, where the first activation's
      *> re-OPEN after its own CLOSE WITH LOCK answered 38.
      *> Why each leg can fail: a registry that keeps the lock of a
      *> displaced connector answers 38 to the second activation's
      *> OPENs (the defect PB6522 fixed); one that never locked answers
      *> 00 to the first activation's re-OPENs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6522M.
       PROCEDURE DIVISION.
           CALL "PB6522S"
           CANCEL "PB6522S"
           CALL "PB6522S"
           STOP RUN.
       END PROGRAM PB6522M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6522S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "pb6522s.dat" FILE STATUS IS ST.
           SELECT I1 ASSIGN TO "pb6522i.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS K1
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  S1.
       01  S1-REC PIC X(4).
       FD  I1.
       01  I1-REC.
           05 K1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST  PIC XX.
       PROCEDURE DIVISION.
       P-SEQ.
           OPEN OUTPUT S1
           DISPLAY "S1 OPEN " ST
           CLOSE S1 WITH LOCK
           DISPLAY "S1 CLOSE " ST
           OPEN INPUT S1
           DISPLAY "S1 REOPEN " ST.
       P-IDX.
           OPEN OUTPUT I1
           DISPLAY "I1 OPEN " ST
           CLOSE I1 WITH LOCK
           DISPLAY "I1 CLOSE " ST
           OPEN INPUT I1
           DISPLAY "I1 REOPEN " ST
           GOBACK.
       END PROGRAM PB6522S.
