      *>--- conformance-case
      *> id: record_size_in_bytes_and_implicit_clause
      *> rules: [GR-13.18.43.4-5, 2002-GR-13.16.41.3-1,
      *>    2002-GR-13.16.41.3-5, 2002-GR-13.16.41.3-11,
      *>    2014-GR-13.18.43.3-11, GR-13.18.43.4-11,
      *>    2014-GR-13.18.43.3-5, GR-13.18.43.4-2,
      *>    2014-GR-13.18.43.3-2, 2002-GR-13.16.41.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.41.3 GR1: a RECORD clause "specifies a record
      *> size in terms of bytes". The size of a national item is
      *> the implementor's, and BYTE-LENGTH gives it (§2002:15.11):
      *> a record of five national characters is written with that
      *> number in the DEPENDING ON item, and a READ puts the same
      *> number there (GR15), whatever it is; the content comes
      *> back whole. A size counted in characters is another number
      *> wherever a national character has more than one byte. The
      *> same holds of an alphanumeric record.
      *> GR5: file B has no RECORD clause. The implicit one has the
      *> largest record as its record size or its maximum, so the
      *> seven characters of the longer record are all kept.
      *> §2023:13.18.43.4 GR5 keeps the rule. Fails if file B holds
      *> fewer characters than its largest record.
      *> Where format 2 is implied, "integer-2 shall be the record size
      *> of the smallest record description entry", so the record of
      *> three characters is written too, and its content comes back;
      *> with format 1 it comes back as well. The entry of five
      *> characters stands last: the largest is not the last one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECBYT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "RECBYTA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT C ASSIGN TO "RECBYTC.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "RECBYTB.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  A RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
             DEPENDING ON L.
       01  A-N PIC N(5).
       FD  C RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
             DEPENDING ON L.
       01  C-X PIC X(5).
       FD  B.
       01  B-3 PIC X(3).
       01  B-7 PIC X(7).
       01  B-5 PIC X(5).
       WORKING-STORAGE SECTION.
       01  L PIC 9(3).
       01  W-N PIC N(5) VALUE N"ABCDE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT A B C
           MOVE W-N TO A-N
           MOVE FUNCTION BYTE-LENGTH (A-N) TO L
           WRITE A-N
           MOVE "VWXYZ" TO C-X
           MOVE FUNCTION BYTE-LENGTH (C-X) TO L
           WRITE C-X
           MOVE "ABC" TO B-3
           WRITE B-3
           MOVE "SEVENTH" TO B-7
           WRITE B-7
           CLOSE A B C
           OPEN INPUT A B C
           MOVE 0 TO L
           READ A
               AT END DISPLAY "WRONG: AT END"
           END-READ
           IF L = FUNCTION BYTE-LENGTH (W-N)
               DISPLAY "NATIONAL RECORD IN BYTES"
           ELSE
               DISPLAY "WRONG: NATIONAL RECORD IN BYTES"
           END-IF
           IF A-N = W-N
               DISPLAY "NATIONAL RECORD WHOLE"
           ELSE
               DISPLAY "WRONG: NATIONAL RECORD WHOLE"
           END-IF
           MOVE 0 TO L
           READ C
               AT END DISPLAY "WRONG: AT END"
           END-READ
           IF L = FUNCTION BYTE-LENGTH (C-X)
               DISPLAY "ALPHANUMERIC RECORD IN BYTES"
           ELSE
               DISPLAY "WRONG: ALPHANUMERIC RECORD IN BYTES"
           END-IF
           DISPLAY C-X
           READ B
               AT END DISPLAY "WRONG: AT END"
           END-READ
           DISPLAY B-3
           READ B
               AT END DISPLAY "WRONG: AT END"
           END-READ
           DISPLAY B-7
           CLOSE A B C
           STOP RUN.
