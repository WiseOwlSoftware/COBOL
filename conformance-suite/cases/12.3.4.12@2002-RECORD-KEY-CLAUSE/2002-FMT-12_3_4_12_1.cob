      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_12_1
      *> rules: [2002-FMT-12.3.4.12.1, 2002-FMT-12.3.4.1]
      *> accept: [2002]
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.12.1, the second alternative of the format:
      *> record-key-name-1 SOURCE IS data-name-2 and one more
      *> data-name. §2002:12.3.4.12.3 GR2: "Record-key-name-1 defines a
      *> record key consisting of the concatenation of all occurrences
      *> of data-name-2 in the order specified". The key is REC-B and
      *> then REC-A, which are not in that order in the record. A
      *> second record with the key BBBAAA is a duplicate, and READ KEY
      *> IS with the record-key-name gives the record of each of the
      *> two keys.
      *> A compiler that refuses the SOURCE phrase does not compile the
      *> program. One that takes only one of the data items, or none,
      *> as the key displays NO DUPLICATE or finds another record. The
      *> phrase depends on the processor (§2002:B.3 item 26), hence
      *> requires A.3-40.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLITKY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDXF ASSIGN TO "SPLITKEY"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FULLKEY SOURCE IS REC-B REC-A.
       DATA DIVISION.
       FILE SECTION.
       FD  IDXF.
       01  IDX-REC.
           05 REC-A      PIC X(3).
           05 REC-B      PIC X(3).
           05 REC-D      PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDXF
           MOVE "AAA" TO REC-A
           MOVE "BBB" TO REC-B
           MOVE "SECOND" TO REC-D
           WRITE IDX-REC
               INVALID KEY DISPLAY "BAD WRITE 1"
           END-WRITE
           MOVE "ZZZ" TO REC-A
           MOVE "AAA" TO REC-B
           MOVE "FIRST" TO REC-D
           WRITE IDX-REC
               INVALID KEY DISPLAY "BAD WRITE 2"
           END-WRITE
           MOVE "AAA" TO REC-A
           MOVE "BBB" TO REC-B
           MOVE "DUP" TO REC-D
           WRITE IDX-REC
               INVALID KEY DISPLAY "DUPLICATE"
               NOT INVALID KEY DISPLAY "NO DUPLICATE"
           END-WRITE
           CLOSE IDXF
           OPEN INPUT IDXF
           MOVE "BBB" TO REC-B
           MOVE "AAA" TO REC-A
           MOVE SPACES TO REC-D
           READ IDXF KEY IS FULLKEY
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY REC-D
           END-READ
           MOVE "AAA" TO REC-B
           MOVE "ZZZ" TO REC-A
           MOVE SPACES TO REC-D
           READ IDXF KEY IS FULLKEY
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY REC-D
           END-READ
           CLOSE IDXF
           STOP RUN.
