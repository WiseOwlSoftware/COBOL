      *>--- conformance-case
      *> id: pb6854-idx-key-in-non-global-record-85
      *> rules: [1985-SR-IX.4.9.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6854 (PB6752's witness gap 2) - a contained program WRITEs a
      *> record that is a global name (its own GLOBAL clause) of an INDEXED
      *> file whose FD has no GLOBAL clause. The RECORD KEY and the ALTERNATE
      *> RECORD KEY are described in KREC, a SECOND 01 of the same FD that is
      *> NOT global and LONGER than XREC (12 bytes against 10). "When the
      *> logical records of a file are described with more than one record
      *> description, these records automatically share the same record area
      *> in storage" (§1985:IX.4.5.4 GR6, cite.py --check OK), so the keys of
      *> the record written through XREC are the bytes KREC names, and the
      *> contained program's WRITE reads them without naming KREC; KREC is
      *> the largest record, the one that describes the file's record area.
      *> §1985:IX.4.9.3 SR2: record-name-1 is a logical record of the file;
      *> §1985:X.4.6.4 GR2: a contained program "may reference that name
      *> without describing it again"; no 1985 rule asks the FD or every
      *> record of it to be GLOBAL.
      *> Expected, by the rules: WRITE of "A01xxfirst" and "B02yysecnd" -> 00;
      *> a second WRITE of key A01 -> 22 (prime key already present) with
      *> INVALID KEY run; READ by the prime key B02 returns "secnd" in the
      *> data part (its first five positions: the record written is the 10
      *> positions of XREC, §1985:IX.4.5.4 GR6 leaves the rest of the area
      *> undefined), READ by the alternate key "xx" returns the A01 record.
      *> A compiler that gives the contained program no place for KREC's
      *> items crashes, or writes records with no key bytes (every WRITE
      *> would then be the same key and the second would be 22).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "pb6854k.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS XKEY
               ALTERNATE RECORD KEY IS XALT WITH DUPLICATES
               FILE STATUS IS XST.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  KREC.
           05 XKEY PIC X(3).
           05 XALT PIC X(2).
           05 XDAT PIC X(7).
       01  XREC IS GLOBAL PIC X(10).
       WORKING-STORAGE SECTION.
       01  XST PIC XX.
       01  STAGE PIC X(10) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           MOVE "A01xxfirst" TO STAGE.
           MOVE "ZZ" TO XST.
           CALL "PB6854KW".
           DISPLAY "W1 " XST.
           MOVE "B02yysecnd" TO STAGE.
           MOVE "ZZ" TO XST.
           CALL "PB6854KW".
           DISPLAY "W2 " XST.
           MOVE "A01zzagain" TO STAGE.
           MOVE "ZZ" TO XST.
           CALL "PB6854KW".
           DISPLAY "W3 " XST.
           CLOSE XF.
           OPEN INPUT XF.
           MOVE "B02" TO XKEY.
           READ XF INVALID KEY DISPLAY "INV".
           DISPLAY "K[" XDAT(1:5) "]".
           MOVE "xx" TO XALT.
           READ XF KEY IS XALT INVALID KEY DISPLAY "INV".
           DISPLAY "A[" XKEY "]".
           CLOSE XF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854KW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO XREC.
           WRITE XREC INVALID KEY DISPLAY "WINV".
           EXIT PROGRAM.
       END PROGRAM PB6854KW.
       END PROGRAM PB6854K.
