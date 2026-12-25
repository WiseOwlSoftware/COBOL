      *>--- conformance-case
      *> id: SR-14_9_35_3-7
      *> rules: [SR-14.9.35.3-7, 2014-SR-14.9.33.2-6,
      *>    2002-SR-14.8.33.2-7, DOC-A.4.13-1]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:14.9.35.3 SR7 (§2014:14.9.33.2 SR6 and §2002:14.8.33.2
      *> SR7 the same) restricts the subscript of a bit item when "the
      *> FILE phrase is specified": it consists of "only fixed-point
      *> numeric literals or arithmetic expressions in which all
      *> operands are fixed-point numeric literals".
      *> REWRITTEN: with the FILE phrase the subscript is an expression
      *> of two literals. REWRITTEN WITHOUT FILE: the statement names
      *> the record, so the subscript may be a data item; the record
      *> then holds the third element.
      *> Fails when a compiler refuses an expression of literals, or a
      *> data item as subscript in the statement without the FILE
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITREWR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BFILE ASSIGN TO "BITREWR.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  BFILE.
       01  REC-BITS PIC 1(8) USAGE BIT.
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-TABLE.
           05 WS-TAB PIC 1(8) USAGE BIT OCCURS 3 TIMES.
       01  WS-IX PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"00000000" TO WS-TAB(1)
           MOVE B"10100101" TO WS-TAB(2)
           MOVE B"11111111" TO WS-TAB(3)
           OPEN OUTPUT BFILE
           MOVE B"11110000" TO REC-BITS
           WRITE REC-BITS
           CLOSE BFILE
           OPEN I-O BFILE
           READ BFILE
               AT END DISPLAY "NO RECORD"
           END-READ
           IF REC-BITS = B"11110000"
               DISPLAY "ORIGINAL"
           END-IF
           REWRITE FILE BFILE FROM WS-TAB(1 + 1)
           CLOSE BFILE
           OPEN INPUT BFILE
           READ BFILE
               AT END DISPLAY "NO RECORD"
           END-READ
           IF REC-BITS = B"10100101"
               DISPLAY "REWRITTEN"
           ELSE
               DISPLAY "WRONG"
           END-IF
           CLOSE BFILE
           OPEN I-O BFILE
           READ BFILE
               AT END DISPLAY "NO RECORD"
           END-READ
           REWRITE REC-BITS FROM WS-TAB(WS-IX)
           CLOSE BFILE
           OPEN INPUT BFILE
           READ BFILE
               AT END DISPLAY "NO RECORD"
           END-READ
           IF REC-BITS = B"11111111"
               DISPLAY "REWRITTEN WITHOUT FILE"
           ELSE
               DISPLAY "WRONG"
           END-IF
           CLOSE BFILE
           STOP RUN.
