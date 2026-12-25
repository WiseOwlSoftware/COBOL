      *>--- conformance-case
      *> id: pb7263_rewrite_file_runtime_length
      *> rules: [GR-14.9.35.4-9, GR-14.9.35.4-16, GR-14.9.35.4-14,
      *>    2014-GR-14.9.33.3-8, 2014-SR-14.9.33.2-7,
      *>    2014-GR-14.9.33.3-16, 2002-GR-14.8.33.3-16, 2014-SR-14.9.33.2-6, SR-14.9.35.3-7, 2002-GR-14.8.33.3-8,
      *>    2002-SR-14.8.33.2-7]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13,
      *>    A.4.12]
      *> source-format: fixed
      *>---
      *> Fails if the size is not that of the operand at run time.
      *> kb/Work PB7263 - the length of the implicit record of REWRITE
      *> FILE file-name-1 FROM an operand whose length is known only at
      *> run time: a reference-modified identifier-1 and a character
      *> function's returned value.
      *> THE RULE (cite.py --check, each OK):
      *>   §2023:14.9.35.4 GR9a (§2002:14.8.33.3 GR8a) implicit-record-1
      *>     is treated "as though implicit-record-1 were a record
      *>     description entry subordinate to the file description entry
      *>     having the same class, category, usage, and length as the
      *>     returned value of the intrinsic function", and, for an
      *>     identifier-1 that is no function, "having the same
      *>     description as identifier-1" (GR9, its item b).
      *>   §2023:14.9.35.4 GR16 (§2002:14.8.33.3 GR16) "For a record
      *>     sequential file, if the number of bytes in the data item
      *>     referenced by identifier-1 ... is not equal to the number
      *>     of bytes in the record being replaced, the execution of the
      *>     REWRITE statement is unsuccessful and the I-O status in the
      *>     rewrite file connector is set to '44'".
      *>   §2023:14.9.35.4 GR14 (§2002:14.8.33.3 GR14): on an
      *>     unsuccessful REWRITE "no logical record updating takes
      *>     place".
      *> EXPECTED, each record of TFILE being 10 bytes (PIC X(10)):
      *> WS-SRC(2:N) with N = 10 is a 10-character item, so the record
      *> is replaced (00) by "bcdefghijk". FUNCTION UPPER-CASE of the
      *> 10-character WS-SRC(1:N) returns 10 characters (§2023:15.97.4
      *> RV5, "the same length as argument-1"), so the record is
      *> replaced (00) by "ABCDEFGHIJ". FUNCTION REVERSE of the
      *> 12-character WS-SRC returns 12 characters, not 10 bytes: '44',
      *> and the record stays "ABCDEFGHIJ". NFILE's record is PIC N(4);
      *> FUNCTION UPPER-CASE of the PIC N(4) WS-NSRC returns 4 national
      *> characters, the record's own size, so it is replaced (00) by
      *> "ABCD".
      *> Each leg can fail: an implicit record sized by the description
      *> of the implementor's run-time-length carrier, not by the value
      *> it holds, is refused '44' where the length is equal, or
      *> replaces the record where it is not.
      *> NLITERAL: by GR9 the implicit record has the class, category,
      *> usage and length of literal-1. N"efgh" is national and has the 4
      *> national positions of NREC, so the status is 00 and NREC holds
      *> efgh. A compiler that takes the literal as alphanumeric releases
      *> 4 alphanumeric characters: 44, or another content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7263RW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "PB7263T"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT NFILE ASSIGN TO "PB7263N"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       FD  NFILE.
       01  NREC PIC N(4).
       WORKING-STORAGE SECTION.
       01  WS-SRC PIC X(12) VALUE "abcdefghijkl".
       01  WS-NSRC PIC N(4) VALUE N"abcd".
       01  FS PIC XX.
       01  N PIC 99 VALUE 10.
       01  NREC-E PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON
               TFILE NFILE.
       IO-USE-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       IO-MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "0123456789" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN I-O TFILE
           READ TFILE
           REWRITE FILE TFILE FROM WS-SRC(2:N)
           DISPLAY "REFMOD " FS
           CLOSE TFILE
           OPEN I-O TFILE
           READ TFILE
           DISPLAY TREC
           REWRITE FILE TFILE FROM FUNCTION UPPER-CASE(WS-SRC(1:N))
           DISPLAY "UPPER " FS
           CLOSE TFILE
           OPEN I-O TFILE
           READ TFILE
           DISPLAY TREC
           REWRITE FILE TFILE FROM FUNCTION REVERSE(WS-SRC)
           DISPLAY "REVERSE " FS
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
           DISPLAY TREC
           CLOSE TFILE
           OPEN I-O TFILE
           READ TFILE
           REWRITE FILE TFILE FROM "abcdefghijkl"
           DISPLAY "LITERAL " FS
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
           DISPLAY TREC
           CLOSE TFILE
           OPEN OUTPUT NFILE
           MOVE N"wxyz" TO NREC
           WRITE NREC
           CLOSE NFILE
           OPEN I-O NFILE
           READ NFILE
           REWRITE FILE NFILE FROM FUNCTION UPPER-CASE(WS-NSRC)
           DISPLAY "NATIONAL " FS
           CLOSE NFILE
           OPEN INPUT NFILE
           READ NFILE
           IF NREC = N"ABCD"
               MOVE "ABCD" TO NREC-E
           ELSE
               MOVE ALL "?" TO NREC-E
           END-IF
           DISPLAY NREC-E
           CLOSE NFILE
           OPEN I-O NFILE
           READ NFILE
           REWRITE FILE NFILE FROM N"efgh"
           DISPLAY "NLITERAL " FS
           CLOSE NFILE
           OPEN INPUT NFILE
           READ NFILE
           IF NREC = N"efgh"
               DISPLAY "EFGH"
           ELSE
               DISPLAY "OTHER CONTENT"
           END-IF
           CLOSE NFILE
           STOP RUN.
