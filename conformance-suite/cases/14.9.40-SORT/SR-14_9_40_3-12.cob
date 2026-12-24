      *>--- conformance-case
      *> id: SR-14_9_40_3-12
      *> rules: [SR-14.9.40.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR12: "If file-name-2 references a relative or an
      *> indexed file, its access mode shall be sequential or dynamic." RELF
      *> is a relative file in sequential access, IDXF an indexed file in
      *> dynamic access.
      *> Fails if the compiler refuses either file, or if one of them is not
      *> read from its first record to its last.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTREL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "RELF.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT IDXF ASSIGN TO "IDXF.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-REC.
           SELECT SRTF ASSIGN TO "SRTF.TMP".
           SELECT OUTF ASSIGN TO "OUTF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  REL-REC PIC X(5).
       FD  IDXF.
       01  IDX-REC PIC X(5).
       SD  SRTF.
       01  SRT-REC.
           05 SRT-KEY PIC X(5).
       FD  OUTF.
       01  OUT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RELF
           MOVE "PEACH" TO REL-REC
           WRITE REL-REC
           MOVE "APPLE" TO REL-REC
           WRITE REL-REC
           MOVE "MANGO" TO REL-REC
           WRITE REL-REC
           CLOSE RELF
           OPEN OUTPUT IDXF
           MOVE "BERRY" TO IDX-REC
           WRITE IDX-REC
           MOVE "QUINC" TO IDX-REC
           WRITE IDX-REC
           CLOSE IDXF
           SORT SRTF ON ASCENDING KEY SRT-KEY
               USING RELF IDXF
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL WS-EOF = "Y"
               READ OUTF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
