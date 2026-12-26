      *>--- conformance-case
      *> id: pb7032_indexed_duplicate_keys_85
      *> rules: [1985-GR-IX.4.5.4-14, 1985-SR-IX.4.6.3-2,
      *>     1985-GR-IX.4.6.4-7, 1985-GR-IX.4.6.4-15, 1985-GR-IX.4.9.4-16,
      *>    2014-GR-14.9.33.3-12, 2002-GR-14.8.29.3-18,
      *>    GR-14.9.35.4-13, 2014-GR-14.9.29.3-19]
      *> accept: {from: 85}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.9.4 GR16, §1985:IX.4.5.4 GR14, §1985:IX.4.6.4 GR7,
      *> GR15 and §1985:IX.4.6.3 SR2. An indexed file whose alternate
      *> record key allows duplicates takes five records, written in the
      *> order 001 bb, 002 aa, 003 bb, 004 aa, 005 bb. Read in the order
      *> of the alternate key, the records of one value come in the
      *> order they were released: 002 004 for aa, then 001 003 005 for
      *> bb. A random READ on a duplicated alternate key finds the
      *> first of its records (§1985:IX.4.5.4 GR17: 002). A REWRITE that
      *> leaves the alternate key as it was leaves the order alone
      *> (§1985:IX.4.6.4 GR15a). A REWRITE that gives record 002 the
      *> value bb places it last of the bb records
      *> (§1985:IX.4.6.4 GR15b): 004, then 001 003 005 002. A REWRITE
      *> does not affect the file position indicator
      *> (§1985:IX.4.6.4 GR7): after START on bb and a READ NEXT that
      *> gives 001, a REWRITE of 001 does not move the next READ NEXT
      *> off 003. REWRITE names its record qualified by the file, as
      *> §1985:IX.4.6.3 SR2 allows. Each leg fails if an order is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032I03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXD ASSIGN TO "PB7032I3"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS D-KEY
               ALTERNATE RECORD KEY IS D-ALT WITH DUPLICATES
               FILE STATUS IS WS-SD.
       DATA DIVISION.
       FILE SECTION.
       FD  IXD.
       01  D-REC.
           05  D-KEY        PIC X(3).
           05  D-ALT        PIC X(2).
           05  D-DATA       PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-SD            PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXD.
           MOVE "001" TO D-KEY.
           MOVE "bb" TO D-ALT.
           MOVE "x01" TO D-DATA.
           WRITE D-REC INVALID KEY DISPLAY "W1 INVALID " WS-SD.
           MOVE "002" TO D-KEY.
           MOVE "aa" TO D-ALT.
           MOVE "x02" TO D-DATA.
           WRITE D-REC INVALID KEY DISPLAY "W2 INVALID " WS-SD.
           MOVE "003" TO D-KEY.
           MOVE "bb" TO D-ALT.
           MOVE "x03" TO D-DATA.
           WRITE D-REC INVALID KEY DISPLAY "W3 INVALID " WS-SD.
           MOVE "004" TO D-KEY.
           MOVE "aa" TO D-ALT.
           MOVE "x04" TO D-DATA.
           WRITE D-REC INVALID KEY DISPLAY "W4 INVALID " WS-SD.
           MOVE "005" TO D-KEY.
           MOVE "bb" TO D-ALT.
           MOVE "x05" TO D-DATA.
           WRITE D-REC INVALID KEY DISPLAY "W5 INVALID " WS-SD.
           CLOSE IXD.
           OPEN I-O IXD.
           DISPLAY "ORDER 1".
           PERFORM SHOW-ALL.
           MOVE "aa" TO D-ALT.
           READ IXD KEY IS D-ALT
               INVALID KEY DISPLAY "K INVALID"
               NOT INVALID KEY DISPLAY "K " D-KEY
           END-READ.
           MOVE "y02" TO D-DATA.
           REWRITE D-REC OF IXD
               INVALID KEY DISPLAY "RW INVALID " WS-SD.
           DISPLAY "ORDER 2".
           PERFORM SHOW-ALL.
           MOVE "aa" TO D-ALT.
           READ IXD KEY IS D-ALT
               INVALID KEY DISPLAY "K INVALID"
               NOT INVALID KEY DISPLAY "K " D-KEY
           END-READ.
           MOVE "bb" TO D-ALT.
           REWRITE D-REC IN IXD
               INVALID KEY DISPLAY "RW INVALID " WS-SD.
           DISPLAY "ORDER 3".
           PERFORM SHOW-ALL.
           MOVE "bb" TO D-ALT.
           START IXD KEY IS NOT LESS THAN D-ALT
               INVALID KEY DISPLAY "S INVALID".
           READ IXD NEXT RECORD
               AT END DISPLAY "P1 END"
               NOT AT END DISPLAY "P1 " D-KEY
           END-READ.
           MOVE "z01" TO D-DATA.
           REWRITE D-REC OF IXD
               INVALID KEY DISPLAY "RW INVALID " WS-SD.
           READ IXD NEXT RECORD
               AT END DISPLAY "P2 END"
               NOT AT END DISPLAY "P2 " D-KEY
           END-READ.
           CLOSE IXD.
           STOP RUN.
       SHOW-ALL.
           MOVE "aa" TO D-ALT.
           START IXD KEY IS NOT LESS THAN D-ALT
               INVALID KEY DISPLAY "S INVALID".
           PERFORM 6 TIMES
               READ IXD NEXT RECORD
                   AT END DISPLAY "END"
                   NOT AT END DISPLAY D-KEY " " D-ALT " " D-DATA
               END-READ
           END-PERFORM.
