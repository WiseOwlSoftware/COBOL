      *>--- conformance-case
      *> id: start-item-longer-than-the-prime-key-85
      *> rules: [1985-SR-IX.4.7.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.7.3 SR4 b.: data-name-1 may be an alphanumeric
      *> item "whose leftmost character position within a record of
      *> the file corresponds to the leftmost character position of
      *> a record key associated with file-name-1 and whose length
      *> is not greater than the length of that record key". F-A4
      *> has 4 characters and begins the alternate key F-A of 6: it
      *> is allowed, although the prime key F-K has only 2. The
      *> alternate key becomes the key of reference (§1985:IX.4.7.4
      *> GR10 c.) and is compared in the length of F-A4 (GR4): the
      *> first record whose alternate key begins with BBBB is K3,
      *> and K2 follows it. Fails if the length is compared with
      *> that of the prime key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133STRA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M133STRA.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               ALTERNATE RECORD KEY IS F-A.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R.
           05  F-K PIC X(2).
           05  F-A.
               10  F-A4 PIC X(4).
               10  F-A2 PIC X(2).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "K1CCCC01" TO F-R.
           WRITE F-R INVALID KEY DISPLAY "W1 INVALID".
           MOVE "K2BBBB02" TO F-R.
           WRITE F-R INVALID KEY DISPLAY "W2 INVALID".
           MOVE "K3BBBB01" TO F-R.
           WRITE F-R INVALID KEY DISPLAY "W3 INVALID".
           MOVE "K4AAAA09" TO F-R.
           WRITE F-R INVALID KEY DISPLAY "W4 INVALID".
           CLOSE F.
           OPEN INPUT F.
           MOVE "K9BBBB99" TO F-R.
           START F KEY IS EQUAL TO F-A4
               INVALID KEY DISPLAY "START INVALID".
           PERFORM R1 2 TIMES.
           CLOSE F.
           STOP RUN.
       R1.
           READ F NEXT RECORD AT END DISPLAY "EARLY END".
           DISPLAY F-K " " F-A.
