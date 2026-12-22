      *>--- conformance-case
      *> id: pb7843_external_file_records_by_name
      *> rules: [GR-13.18.22.4-4, GR-13.18.22.4-5, GR-13.18.22.4-6, 2014-GR-13.18.22.3-2, 2014-GR-13.18.22.3-3, 2014-GR-13.18.22.3-4, 2002-GR-13.16.20.3-2, 2002-GR-13.16.20.3-3, 2002-GR-13.16.20.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.18.22.4 GR4 b) (2014 13.18.22.3 GR2 b), 2002 13.16.20.3 GR2 b)): "the data contained in all
      *> record description entries subordinate to that file description entry is external", and GR5 (2014, 2002 GR3): "If
      *> literal-1 is not specified, the externalized name of the file connector or record is the name specified in the
      *> file description entry or the data-name format of the entry-name clause, respectively." Each record of the file is
      *> an external record of its own name, and GR6 (2014, 2002 GR4) compares the descriptions of one record: "the records
      *> shall define the same number of bytes".
      *> PB7843A describes R1 and R2, PB7843B only R1 and PB7843C only R2, each like the others' record of its name, and the
      *> RECORD clause gives the three entries the same smallest and largest record size (13.4.5.4 GR2 d)). R1's ten bytes are
      *> the first ten of R2, one area (13.18.33.4 GR3). PB7843B is activated first and describes the smaller record: the
      *> area still holds the 100 bytes of R2 that PB7843C stores and PB7843A reads.
      *> Why it can fail: the records of the file compared as one area, which refuses the program (10 bytes against 100), or
      *> an area as large as the first element's own records, which loses R2's last 90 bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7843.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7843.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT XF.
           MOVE "AAAAAAAAAA" TO R1.
           CALL "PB7843C".
           DISPLAY "R1 [" R1 "]".
           CALL "PB7843A".
           CLOSE XF.
           STOP RUN.
       END PROGRAM PB7843.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7843C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7843.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
       01  R2 PIC X(100).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "R2 [" R2 (1:10) "]".
           MOVE ALL "B" TO R2.
           MOVE "CDE" TO R2 (98:3).
           GOBACK.
       END PROGRAM PB7843C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7843A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7843.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
       01  R1 PIC X(10).
       01  R2 PIC X(100).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "R1 [" R1 "] R2 [" R2 (91:10) "]".
           GOBACK.
       END PROGRAM PB7843A.
