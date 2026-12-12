      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_3_2_4-6
      *> rules: [1985-GR-IX.3.2.4-6]
      *> accept: [85]
      *>---
      *> §1985:IX.3.2.4 GR6 (THE FILE DESCRIPTION ENTRY). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. VALOFIX.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IDX-FILE ASSIGN TO "IDXFILE"
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS SEQUENTIAL
000900         RECORD KEY IS IDX-KEY.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  IDX-FILE
001300     LABEL RECORDS ARE STANDARD
001400     VALUE OF FILE-ID IS "IDXFILE".
001500 01  IDX-REC.
001600     05 IDX-KEY  PIC X(4).
001700     05 IDX-DATA PIC X(16).
001800 PROCEDURE DIVISION.
001900 MAIN-PARA.
002000     DISPLAY "VALUE OF ACCEPTED".
002100     EXIT PROGRAM.
       END PROGRAM VALOFIX.
      *>--- test
      *> id: 1985-SR-IX_3_2_3-1
      *> rules: [1985-SR-IX.3.2.3-1]
      *> portable: unverified
      *>---
      *> §1985:IX.3.2.3 SR1 (THE FILE DESCRIPTION ENTRY). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0001 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IDX-KEY.
       DATA DIVISION.
       FILE SECTION.
           IDX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IDX-REC.
           05  IDX-KEY  PIC X(5).
           05  IDX-DATA PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: g85_bf22_03
      *> rules: [1985-SR-IX.3.2.3-2]
      *> accept: [85]
      *>---
      *> §1985:IX.3.2.3 SR2 - the clauses after file-name-1 in any order
      *> (indexed file). RULE (cite.py OK): "The clauses which follow
      *> file-name-1 may appear in any order." The printed order
      *> (§1985:IX.3.2.2) is BLOCK, RECORD, LABEL, VALUE OF, DATA. XF
      *> writes them REVERSED: DATA / LABEL / RECORD / BLOCK. The program
      *> must translate at 85 and the file must work. DERIVATION: two
      *> 6-character records with keys 01 and 02 written in ascending key
      *> order, read back sequentially, then AT END:
      *> R1=01AAAA R2=02BBBB EOF.
      *> A leg fails if the reversed order is refused or the records
      *> differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2203.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85BF223.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XF-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  XF
           DATA RECORD IS XF-REC
           LABEL RECORDS ARE STANDARD
           RECORD CONTAINS 6 CHARACTERS
           BLOCK CONTAINS 1 RECORDS.
       01  XF-REC.
           02  XF-KEY PIC XX.
           02  XF-DATA PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT XF.
           MOVE "01AAAA" TO XF-REC.
           WRITE XF-REC INVALID KEY DISPLAY "BAD1".
           MOVE "02BBBB" TO XF-REC.
           WRITE XF-REC INVALID KEY DISPLAY "BAD2".
           CLOSE XF.
           OPEN INPUT XF.
           READ XF AT END DISPLAY "EOF1".
           DISPLAY "R1=" XF-REC.
           READ XF AT END DISPLAY "EOF2".
           DISPLAY "R2=" XF-REC.
           READ XF AT END DISPLAY "EOF".
           CLOSE XF.
           EXIT PROGRAM.
       END PROGRAM G85BF2203.
      *>--- test
      *> id: 1985-SR-IX_3_2_3-3
      *> rules: [1985-SR-IX.3.2.3-3]
      *>---
      *> §1985:IX.3.2.3 SR3 (THE FILE DESCRIPTION ENTRY, indexed
      *> I-O): "One or more record description entries must follow
      *> the file description entry." The indexed file's FD below has
      *> a RECORD clause and no record description entry, which the
      *> rule forbids. A refusal at 85: a compiler that accepts the
      *> FD fails (kb/Work PB5071).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5071IX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "N5071IX"
               ORGANIZATION IS INDEXED
               RECORD KEY IS IDX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  IDX-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
