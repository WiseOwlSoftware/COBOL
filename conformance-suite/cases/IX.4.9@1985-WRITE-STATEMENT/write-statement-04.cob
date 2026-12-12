      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_4_9_4-9
      *> rules: [1985-GR-IX.4.9.4-9]
      *> accept: [85]
      *>---
      *> §1985:IX.4.9.4 GR9 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NIKTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IDX-KEY
               FILE STATUS IS WS-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IDX-REC.
           05  IDX-KEY  PIC X(4).
           05  IDX-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STATUS PIC XX VALUE "99".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IDX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STATUS.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE.
           MOVE "0002" TO IDX-KEY.
           MOVE "DATA" TO IDX-DATA.
           WRITE IDX-REC
               INVALID KEY DISPLAY "1 INVALID " WS-STATUS
               NOT INVALID KEY DISPLAY "1 VALID " WS-STATUS.
           DISPLAY "1 END".
           MOVE "0001" TO IDX-KEY.
           WRITE IDX-REC
               INVALID KEY DISPLAY "2 INVALID " WS-STATUS
               NOT INVALID KEY DISPLAY "2 VALID " WS-STATUS.
           DISPLAY "2 END".
           MOVE "0003" TO IDX-KEY.
           WRITE IDX-REC
               INVALID KEY DISPLAY "3 INVALID " WS-STATUS.
           DISPLAY "3 END " WS-STATUS.
           MOVE "0001" TO IDX-KEY.
           WRITE IDX-REC
               NOT INVALID KEY DISPLAY "4 VALID " WS-STATUS.
           DISPLAY "4 END".
           CLOSE IDX-FILE.
           EXIT PROGRAM.
       END PROGRAM NIKTEST.
      *>--- test
      *> id: 1985-SR-IX_4_9_3-1
      *> rules: [1985-SR-IX.4.9.3-1]
      *> portable: unverified
      *>---
      *> §1985:IX.4.9.3 SR1 (THE WRITE STATEMENT). A refusal: the rule
      *> forbids line 22 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTIDX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO DISK1
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IREC-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05 IREC-KEY  PIC X(4).
           05 IREC-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WREC PIC X(10) VALUE "0001ABCDEF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           WRITE IREC FROM IREC
               INVALID KEY DISPLAY "BAD KEY".
           CLOSE IFILE.
           STOP RUN.
      *>--- test
      *> id: pb6752-idx-write-rewrite-status
      *> rules: [1985-SR-IX.4.9.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB6752 - a contained program WRITEs and REWRITEs a
      *> global-name record of an INDEXED file (FD without GLOBAL)
      *> whose FILE STATUS XST is the container's ordinary item. The
      *> RECORD KEY and ALTERNATE RECORD KEY lie inside the global
      *> record. §1985:IX.4.9.3 SR2 asks only that record-name-1 be a
      *> logical record of the file; §1985:X.4.6.4 GR2 lets the
      *> contained program reference it.
      *> Expected, by the rules: WRITE of keys A01 and B02 -> 00; WRITE
      *> of key A01 again (prime key already present) -> 22 and INVALID
      *> KEY runs; REWRITE of the record last read (A01) -> 00.
      *> Each leg fails if the compiler crashes (no place for XST) or
      *> the status of the contained statement is not stored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "pb6752x.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS XKEY
               ALTERNATE RECORD KEY IS XALT WITH DUPLICATES
               FILE STATUS IS XST.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XREC IS GLOBAL.
           05 XKEY PIC X(3).
           05 XALT PIC X(2).
           05 XDAT PIC X(5).
       WORKING-STORAGE SECTION.
       01  XST PIC XX.
       01  STAGE PIC X(10) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           MOVE "A01xxfirst" TO STAGE.
           CALL "PB6752XW".
           DISPLAY "W1 " XST.
           MOVE "B02yysecnd" TO STAGE.
           CALL "PB6752XW".
           DISPLAY "W2 " XST.
           MOVE "A01zzagain" TO STAGE.
           CALL "PB6752XW".
           DISPLAY "W3 " XST.
           CLOSE XF.
           OPEN I-O XF.
           MOVE "A01" TO XKEY.
           READ XF INVALID KEY DISPLAY "INV".
           CALL "PB6752XR".
           DISPLAY "R1 " XST.
           MOVE "A01" TO XKEY.
           READ XF INVALID KEY DISPLAY "INV".
           DISPLAY "[" XREC "]".
           MOVE "B02" TO XKEY.
           READ XF INVALID KEY DISPLAY "INV".
           DISPLAY "[" XREC "]".
           CLOSE XF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752XW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO XREC.
           WRITE XREC INVALID KEY DISPLAY "WINV".
           EXIT PROGRAM.
       END PROGRAM PB6752XW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752XR.
       PROCEDURE DIVISION.
       RW-PARA.
           MOVE "chgd!" TO XDAT.
           REWRITE XREC INVALID KEY DISPLAY "RINV".
           EXIT PROGRAM.
       END PROGRAM PB6752XR.
       END PROGRAM PB6752X.
      *>--- test
      *> id: pb6854-idx-key-in-non-global-record-85
      *> rules: [1985-SR-IX.4.9.3-2]
      *> accept: [85]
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
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854KW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO XREC.
           WRITE XREC INVALID KEY DISPLAY "WINV".
           EXIT PROGRAM.
       END PROGRAM PB6854KW.
       END PROGRAM PB6854K.
      *>--- test
      *> id: 1985-SR-IX_4_9_3-3
      *> rules: [1985-SR-IX.4.9.3-3]
      *> portable: unverified
      *>---
      *> §1985:IX.4.9.3 SR3 (THE WRITE STATEMENT). A refusal: the rule
      *> forbids line 22 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6826 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTIX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXF
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY PIC X(4).
           05 IX-DATA PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001" TO IX-KEY.
           MOVE "DATA" TO IX-DATA.
           WRITE IX-REC.
           CLOSE IX-FILE.
           STOP RUN.
