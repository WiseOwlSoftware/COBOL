      *>--- conformance-case
      *> id: 1985-FMT-VIII_4_4_2
      *> rules: [1985-FMT-VIII.4.4.2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-34, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.4.2 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> OPEN EXTEND names both files, and each is given one more record
      *> after those it holds. A compiler that takes one file-name after
      *> EXTEND, or extends the first file alone, does not show both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELOPN1"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
           SELECT QFILE ASSIGN TO "RELOPN2"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       FD  QFILE.
       01  QREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE QFILE.
           MOVE "AAAAA" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE 1 FAILED".
           MOVE "BBBBB" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE 2 FAILED".
           MOVE "QQQQQ" TO QREC.
           WRITE QREC INVALID KEY DISPLAY "WRITE 3 FAILED".
           CLOSE RFILE QFILE.
           OPEN I-O RFILE INPUT QFILE.
           DISPLAY "OPEN I-O " WS-STAT.
           READ RFILE AT END DISPLAY "EOF 1".
           MOVE "CCCCC" TO RREC.
           REWRITE RREC.
           READ QFILE AT END DISPLAY "EOF 2".
           DISPLAY QREC.
           CLOSE RFILE QFILE.
           OPEN EXTEND RFILE QFILE.
           MOVE "DDDDD" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE 4 FAILED".
           MOVE "RRRRR" TO QREC.
           WRITE QREC INVALID KEY DISPLAY "WRITE 5 FAILED".
           CLOSE RFILE QFILE.
           OPEN INPUT RFILE.
           PERFORM READ-PARA 4 TIMES.
           CLOSE RFILE.
           OPEN INPUT QFILE.
           PERFORM READ-Q 3 TIMES.
           CLOSE QFILE.
           STOP RUN.
       READ-PARA.
           READ RFILE
               AT END DISPLAY "END"
               NOT AT END DISPLAY RREC
           END-READ.
       READ-Q.
           READ QFILE
               AT END DISPLAY "END Q"
               NOT AT END DISPLAY QREC
           END-READ.
