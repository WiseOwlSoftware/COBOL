      *>--- conformance-case
      *> id: l1c25_rewrite_length_differs
      *> rules: [GR-14.9.35.4-18, 1985-GR-VIII.4.6.4-3,
      *>    2014-GR-14.9.33.3-3, 2014-GR-14.9.33.3-17,
      *>    1985-GR-IX.4.6.4-3, 2002-GR-14.8.33.3-3, GR-14.9.35.4-4,
      *>    GR-14.9.35.4-21, 2002-GR-14.8.33.3-20,
      *>    2014-GR-14.9.33.3-20, 2002-GR-13.16.41.3-15,
      *>    2014-GR-13.18.43.3-15, GR-13.18.43.4-15,
      *>    2002-GR-14.8.33.3-22, 2014-GR-14.9.33.3-22,
      *>    GR-14.9.35.4-23]
      *> accept: {from: 85}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.35.4 GR18 — a REWRITE of a relative or indexed file
      *> may replace a record with one of a different length.
      *> "The number of bytes in the record referenced by identifier-1,
      *> the runtime representation of literal-1, or the record
      *> referenced by record-name-1 may differ from the number of
      *> bytes in the record being replaced."
      *> cite.py: OK  §2023:14.9.35.4 GR18  (General rules)
      *> cite.py: OK  §2023:13.18.43.4 GR13a  (General rules) - the REWRITE
      *>   record length is "the content of the data item referenced by
      *>   data-name-1" (DEPENDING ON)
      *> cite.py: OK  §2023:13.18.43.4 GR15  (General rules) - after a
      *>   successful READ data-name-1 holds "the number of bytes in the
      *>   record just read"
      *> Both lengths stay within FROM 5 TO 20, so GR20 ('44') does not
      *> apply; with GR18 the REWRITE succeeds and the new length is
      *> what a later READ reports. (Record sequential files are GR16,
      *> where a length change is unsuccessful; not used here.)
      *> Derivation (each line; LN is zeroed before every READ):
      *>  REL1: record 1 written 10 bytes, rewritten 15 bytes -> 00;
      *>        READ -> LN=  15, "BBBBBBBBBBBBBBB".
      *>  REL2: record 2 written 15 bytes, rewritten 5 bytes -> 00;
      *>        READ -> LN=   5, "DDDDD".
      *>  IDX1: K001 written 10 bytes, rewritten 18 -> 00; READ ->
      *>        LN=  18, "K001EEEEEEEEEEEEEE".
      *>  IDX2: K002 written 16 bytes, rewritten 6 -> 00; READ ->
      *>        LN=   6, "K002FF".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C25E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R-FILE ASSIGN TO "L1C25E1.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS R-KEY
               FILE STATUS IS R-ST.
           SELECT X-FILE ASSIGN TO "L1C25E2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS X-KEY
               FILE STATUS IS X-ST.
       DATA DIVISION.
       FILE SECTION.
       FD R-FILE
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON R-LN.
       01 R-REC PIC X(20).
       FD X-FILE
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON X-LN.
       01 X-REC.
          05 X-KEY  PIC X(4).
          05 X-DATA PIC X(16).
       WORKING-STORAGE SECTION.
       01 R-ST  PIC XX.
       01 X-ST  PIC XX.
       01 R-KEY PIC 9(4).
       01 R-LN  PIC 9(4).
       01 X-LN  PIC 9(4).
       01  R-LN-E PIC ZZZ9.
       01  X-LN-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT R-FILE X-FILE.
           MOVE 1 TO R-KEY. MOVE 10 TO R-LN.
           MOVE ALL "A" TO R-REC. WRITE R-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE 2 TO R-KEY. MOVE 15 TO R-LN.
           MOVE ALL "C" TO R-REC. WRITE R-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE 10 TO X-LN. MOVE "K001" TO X-KEY.
           MOVE ALL "A" TO X-DATA. WRITE X-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE 16 TO X-LN. MOVE "K002" TO X-KEY.
           MOVE ALL "C" TO X-DATA. WRITE X-REC
               INVALID KEY CONTINUE END-WRITE
           .
           CLOSE R-FILE X-FILE.
           OPEN I-O R-FILE X-FILE.
           MOVE 1 TO R-KEY. MOVE 15 TO R-LN.
           MOVE ALL "B" TO R-REC. REWRITE R-REC
               INVALID KEY CONTINUE END-REWRITE
           .
           DISPLAY "REL1 REW=" R-ST.
           MOVE 2 TO R-KEY. MOVE 5 TO R-LN.
           MOVE ALL "D" TO R-REC. REWRITE R-REC
               INVALID KEY CONTINUE END-REWRITE
           .
           DISPLAY "REL2 REW=" R-ST.
           MOVE 18 TO X-LN. MOVE "K001" TO X-KEY.
           MOVE ALL "E" TO X-DATA. REWRITE X-REC
               INVALID KEY CONTINUE END-REWRITE
           .
           DISPLAY "IDX1 REW=" X-ST.
           MOVE 6 TO X-LN. MOVE "K002" TO X-KEY.
           MOVE ALL "F" TO X-DATA. REWRITE X-REC
               INVALID KEY CONTINUE END-REWRITE
           .
           DISPLAY "IDX2 REW=" X-ST.
           CLOSE R-FILE X-FILE.
           OPEN INPUT R-FILE X-FILE.
           MOVE 1 TO R-KEY. MOVE 0 TO R-LN. READ R-FILE
               INVALID KEY CONTINUE END-READ
           .
           MOVE R-LN TO R-LN-E
           DISPLAY "REL1 LN=" R-LN-E " " R-REC(1:R-LN).
           MOVE 2 TO R-KEY. MOVE 0 TO R-LN. READ R-FILE
               INVALID KEY CONTINUE END-READ
           .
           MOVE R-LN TO R-LN-E
           DISPLAY "REL2 LN=" R-LN-E " " R-REC(1:R-LN).
           MOVE "K001" TO X-KEY. MOVE 0 TO X-LN. READ X-FILE
               INVALID KEY CONTINUE END-READ
           .
           MOVE X-LN TO X-LN-E
           DISPLAY "IDX1 LN=" X-LN-E " " X-REC(1:X-LN).
           MOVE "K002" TO X-KEY. MOVE 0 TO X-LN. READ X-FILE
               INVALID KEY CONTINUE END-READ
           .
           MOVE X-LN TO X-LN-E
           DISPLAY "IDX2 LN=" X-LN-E " " X-REC(1:X-LN).
           CLOSE R-FILE X-FILE.
           STOP RUN.
