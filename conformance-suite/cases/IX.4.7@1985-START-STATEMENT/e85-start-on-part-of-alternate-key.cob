      *>--- conformance-case
      *> id: e85-start-on-part-of-alternate-key
      *> rules: [1985-GR-IX.4.7.4-10, 1985-GR-IX.4.7.4-4, 1985-SR-IX.4.7.3-4,
      *>    1985-GR-IX.4.7.4-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.7.4 GR10c: when data-name-1 is not itself a record
      *> key, "the record key whose leftmost character position
      *> corresponds to the leftmost character position of the data
      *> item specified by data-name-1, becomes the key of reference".
      *> X-A1 is the first character of the alternate key X-A. START
      *> KEY IS EQUAL TO X-A1 with B finds the first record in the
      *> order of the alternate key whose key begins with B (GR4: the
      *> longer operand is truncated), and READ NEXT goes on in that
      *> order: B1 of K2, B9 of K1, then the end. On the prime key, or
      *> with a key of reference left as OPEN set it, the first is K1
      *> and K2 follows it, then K3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85K01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "E85K01.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-K
               ALTERNATE RECORD KEY IS X-A.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  X-R.
           05 X-K PIC X(2).
           05 X-A.
            10 X-A1 PIC X.
            10 X-A2 PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT X.
           MOVE "K1B9" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W1 INVALID".
           MOVE "K2B1" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W2 INVALID".
           MOVE "K3A5" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W3 INVALID".
           CLOSE X.
           OPEN INPUT X.
           MOVE "K1B9" TO X-R.
           START X KEY IS EQUAL TO X-A1
               INVALID KEY DISPLAY "START INVALID".
           PERFORM R1 2 TIMES.
           READ X NEXT RECORD
               AT END DISPLAY "END"
               NOT AT END DISPLAY "MORE " X-R.
           CLOSE X.
           STOP RUN.
       R1.
           READ X NEXT RECORD AT END DISPLAY "EARLY END".
           DISPLAY X-K " " X-A.
