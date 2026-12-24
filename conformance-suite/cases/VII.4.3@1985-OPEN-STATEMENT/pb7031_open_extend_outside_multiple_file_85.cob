      *>--- conformance-case
      *> id: pb7031_open_extend_outside_multiple_file_85
      *> rules: [1985-SR-VII.4.3.3-2]
      *> accept: [85]
      *> requires: [A.3-34, multiple-file-tape-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.3 SR2 (THE OPEN STATEMENT), the legal form: "The
      *> EXTEND phrase must not be specified for a multiple file reel."
      *> A and B are the files of one multiple file reel (MULTIPLE FILE
      *> TAPE clause); C is on no such reel, so OPEN EXTEND C is legal.
      *> The files of one multiple file reel are opened one at a time
      *> (§1985:VII.4.3.4 GR20a: "Not more than one of the files may be
      *> in the open mode at one time"). C is created with CCCC, then
      *> extended with DDDD (§1985:VII.4.3.4 GR15: the OPEN EXTEND
      *> positions the file after the last record) and read back.
      *> Expected: the record of each file, then both records of C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "pb7031pa.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "pb7031pb.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT C ASSIGN TO "pb7031pc.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS A POSITION 1
                                       B POSITION 2.
       DATA DIVISION.
       FILE SECTION.
       FD  A.
       01  A-REC PIC X(4).
       FD  B.
       01  B-REC PIC X(4).
       FD  C.
       01  C-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT A.
           MOVE "AAAA" TO A-REC.
           WRITE A-REC.
           CLOSE A.
           OPEN OUTPUT B.
           MOVE "BBBB" TO B-REC.
           WRITE B-REC.
           CLOSE B.
           OPEN OUTPUT C.
           MOVE "CCCC" TO C-REC.
           WRITE C-REC.
           CLOSE C.
           OPEN EXTEND C.
           MOVE "DDDD" TO C-REC.
           WRITE C-REC.
           CLOSE C.
           OPEN INPUT A.
           READ A AT END DISPLAY "A EMPTY".
           DISPLAY "A " A-REC.
           CLOSE A.
           OPEN INPUT B.
           READ B AT END DISPLAY "B EMPTY".
           DISPLAY "B " B-REC.
           CLOSE B.
           OPEN INPUT C.
           READ C AT END DISPLAY "C EMPTY".
           DISPLAY "C " C-REC.
           READ C AT END DISPLAY "C EMPTY".
           DISPLAY "C " C-REC.
           CLOSE C.
           STOP RUN.
