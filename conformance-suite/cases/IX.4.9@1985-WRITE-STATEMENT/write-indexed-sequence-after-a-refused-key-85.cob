      *>--- conformance-case
      *> id: write-indexed-sequence-after-a-refused-key-85
      *> rules: [1985-GR-IX.4.9.4-17]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.9.4 GR17a: the invalid key condition exists "When
      *> the file is open in the sequential access mode, and the file
      *> also is open in the output or extend mode, and the value of
      *> the prime record key is not greater than the value of the
      *> prime record key of the previous record".
      *> A005 is written. A001 is lower and refused, so it is no record
      *> of the file: the previous record is still A005. A003 is
      *> greater than the refused key and lower than A005, so it is
      *> refused too. A006 is written. The file then holds A005 and
      *> A006.
      *> Fails if the key of a refused WRITE is taken for the key of
      *> the previous record: A003 would be written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRSEQREF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "wrseqref.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF
           LABEL RECORDS ARE STANDARD.
       01  IXREC.
           05  IX-KEY  PIC X(4).
       WORKING-STORAGE SECTION.
       01  AT-THE-END  PIC X VALUE "N".
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT IXF.
           MOVE "A005" TO IX-KEY.
           PERFORM WRITE-IT.
           MOVE "A001" TO IX-KEY.
           PERFORM WRITE-IT.
           MOVE "A003" TO IX-KEY.
           PERFORM WRITE-IT.
           MOVE "A006" TO IX-KEY.
           PERFORM WRITE-IT.
           CLOSE IXF.
           OPEN INPUT IXF.
           PERFORM READ-IT UNTIL AT-THE-END = "Y".
           CLOSE IXF.
           STOP RUN.
       WRITE-IT.
           WRITE IXREC
               INVALID KEY DISPLAY "INVALID KEY"
               NOT INVALID KEY DISPLAY "WRITTEN"
           END-WRITE.
       READ-IT.
           READ IXF
               AT END MOVE "Y" TO AT-THE-END
               NOT AT END DISPLAY "IN THE FILE " IX-KEY
           END-READ.
