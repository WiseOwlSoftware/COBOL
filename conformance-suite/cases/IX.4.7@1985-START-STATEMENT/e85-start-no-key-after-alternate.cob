      *>--- conformance-case
      *> id: e85-start-no-key-after-alternate
      *> rules: [1985-GR-IX.4.7.4-10, 1985-GR-IX.4.7.4-11, 1985-GR-IX.4.7.4-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.7.4 GR10: "If the KEY phrase is not specified, the
      *> prime record key specified for file-name-1 becomes the key of
      *> reference", and "the key of reference is also used for
      *> subsequent sequential READ statements". The alternate keys
      *> descend where the prime keys ascend. START on the alternate
      *> key Y2 makes it the key of reference: K2, then K1 (Z1). START
      *> with no KEY phrase and the prime key K2 makes the prime key
      *> the key of reference: K2, then K3. A START that leaves the key
      *> of reference as it was gives K1 there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "E85A05.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-K
               ALTERNATE RECORD KEY IS X-A.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  X-R.
           05 X-K PIC X(2).
           05 X-A PIC X(2).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT X.
           MOVE "K1Z1" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W1 INVALID".
           MOVE "K2Y2" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W2 INVALID".
           MOVE "K3X3" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W3 INVALID".
           CLOSE X.
           OPEN INPUT X.
           MOVE "Y2" TO X-A.
           START X KEY IS EQUAL TO X-A
               INVALID KEY DISPLAY "START 1 INVALID".
           PERFORM R1 2 TIMES.
           MOVE "K2" TO X-K.
           START X INVALID KEY DISPLAY "START 2 INVALID".
           PERFORM R2 2 TIMES.
           CLOSE X.
           STOP RUN.
       R1.
           READ X NEXT RECORD AT END DISPLAY "END".
           DISPLAY "ALTERNATE " X-K.
       R2.
           READ X NEXT RECORD AT END DISPLAY "END".
           DISPLAY "PRIME " X-K.
