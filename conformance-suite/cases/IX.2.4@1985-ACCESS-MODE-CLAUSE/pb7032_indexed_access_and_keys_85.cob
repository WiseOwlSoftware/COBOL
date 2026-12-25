      *>--- conformance-case
      *> id: pb7032_indexed_access_and_keys_85
      *> rules: [1985-FMT-IX.2.3.2, 1985-SR-IX.2.3.3-2, 1985-GR-IX.2.4.4-3,
      *>     1985-GR-IX.2.4.4-4, 1985-SR-IX.2.5.3-2, 1985-SR-IX.2.5.3-3,
      *>     1985-SR-IX.2.5.3-4, 1985-FMT-IX.2.6.2, 1985-GR-IX.2.6.3-1,
      *>     1985-GR-IX.2.6.3-2, 1985-SR-IX.2.7.3-2, 1985-SR-IX.2.7.3-3,
      *>     1985-GR-IX.4.4.4-6, 2014-FMT-12.4.4.1, 1985-FMT-IX.2.4.2, 1985-FMT-IX.4.5.2,
      *>    1985-SR-IX.2.4.3-1]
      *> accept: [85, 2014]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.4.4 GR3, GR4, §1985:IX.2.5.3 SR2 to SR4,
      *> §1985:IX.2.6.3 GR1, GR2 and §1985:IX.2.7.3 SR2, SR3. Three
      *> indexed files: one in dynamic access mode with an alternate
      *> record key that allows duplicates and a second, a group item
      *> of a table of fixed size, that does not; one in random access
      *> mode; one in sequential access mode whose prime key is a group
      *> item. The keys are alphanumeric items of the record and no
      *> alternate key starts where the prime key starts. After OPEN the
      *> first sequential READ gives the first record of the key of
      *> reference, not the second (§1985:IX.4.4.4 GR6): 0001 of the
      *> records written 0003, 0001, 0002. A random READ names the
      *> record by the prime key, or by the alternate key of its KEY
      *> phrase: of the two records AAA the first released is the one
      *> found, and READ NEXT then goes through the duplicates in the
      *> order released, then on to the next alternate key value
      *> (§1985:IX.4.5.4 GR15, GR17, GR4e). A record absent from a
      *> random file is the invalid key condition, status 23
      *> (§1985:IX.1.3.4 GR3); a record written out of ascending prime
      *> key sequence to a file in sequential access mode is status 21
      *> (§1985:IX.1.3.4 GR3, §1985:IX.4.9.4 GR14). A write that
      *> repeats a prime key is status 22 (§1985:IX.1.3.4 GR3).
      *> Each leg fails if a key, an order or a status is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032I01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXA ASSIGN TO "PB7032I1A"
               RESERVE 2 AREAS
               INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS A-KEY
               ALTERNATE RECORD KEY IS A-ALT WITH DUPLICATES
               ALTERNATE RECORD KEY IS A-GRP
               STATUS IS WS-SA.
           SELECT IXB ASSIGN TO "PB7032I1B"
               RESERVE 1 AREA
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS B-KEY
               FILE STATUS IS WS-SB.
           SELECT IXC ASSIGN TO "PB7032I1C"
               RESERVE 3
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS C-KEY
               FILE STATUS IS WS-SC.
       DATA DIVISION.
       FILE SECTION.
       FD  IXA.
       01  A-REC.
           05  A-KEY        PIC X(4).
           05  A-ALT        PIC X(3).
           05  A-GRP.
               10  A-GT     PIC X OCCURS 2 TIMES.
           05  A-DATA       PIC X(4).
       FD  IXB.
       01  B-REC.
           05  B-KEY        PIC X(2).
           05  B-DATA       PIC X(4).
       FD  IXC.
       01  C-REC.
           05  C-KEY.
               10  C-K1     PIC X.
               10  C-K2     PIC X.
           05  C-DATA       PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-SA            PIC XX VALUE "00".
       01  WS-SB            PIC XX.
       01  WS-SC            PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXA.
           DISPLAY "A OPEN OUT " WS-SA.
           MOVE "0003" TO A-KEY.
           MOVE "ZZZ" TO A-ALT.
           MOVE "g3" TO A-GRP.
           MOVE "D003" TO A-DATA.
           WRITE A-REC INVALID KEY DISPLAY "A W3 INVALID " WS-SA.
           MOVE "0001" TO A-KEY.
           MOVE "AAA" TO A-ALT.
           MOVE "g1" TO A-GRP.
           MOVE "D001" TO A-DATA.
           WRITE A-REC INVALID KEY DISPLAY "A W1 INVALID " WS-SA.
           MOVE "0002" TO A-KEY.
           MOVE "AAA" TO A-ALT.
           MOVE "g2" TO A-GRP.
           MOVE "D002" TO A-DATA.
           WRITE A-REC INVALID KEY DISPLAY "A W2 INVALID " WS-SA.
           DISPLAY "A WRITES " WS-SA(1:1).
           CLOSE IXA.
           OPEN INPUT IXA.
           DISPLAY "A OPEN IN " WS-SA.
           READ IXA NEXT RECORD
               AT END DISPLAY "N END"
               NOT AT END DISPLAY "N " A-KEY
           END-READ.
           READ IXA NEXT RECORD
               AT END DISPLAY "N END"
               NOT AT END DISPLAY "N " A-KEY
           END-READ.
           READ IXA NEXT RECORD
               AT END DISPLAY "N END"
               NOT AT END DISPLAY "N " A-KEY
           END-READ.
           READ IXA NEXT RECORD
               AT END DISPLAY "N END " WS-SA
               NOT AT END DISPLAY "N " A-KEY
           END-READ.
           MOVE "0003" TO A-KEY.
           READ IXA
               INVALID KEY DISPLAY "R3 INVALID"
               NOT INVALID KEY DISPLAY "R3 " A-DATA
           END-READ.
           MOVE "0009" TO A-KEY.
           READ IXA
               INVALID KEY DISPLAY "R9 INVALID " WS-SA
               NOT INVALID KEY DISPLAY "R9 " A-DATA
           END-READ.
           MOVE "AAA" TO A-ALT.
           READ IXA KEY IS A-ALT
               INVALID KEY DISPLAY "K1 INVALID"
               NOT INVALID KEY DISPLAY "K1 " A-KEY
           END-READ.
           READ IXA NEXT RECORD
               AT END DISPLAY "K END"
               NOT AT END DISPLAY "K2 " A-KEY
           END-READ.
           READ IXA NEXT RECORD
               AT END DISPLAY "K END"
               NOT AT END DISPLAY "K3 " A-KEY
           END-READ.
           READ IXA NEXT RECORD
               AT END DISPLAY "K END " WS-SA
               NOT AT END DISPLAY "K4 " A-KEY
           END-READ.
           MOVE "g2" TO A-GRP.
           READ IXA KEY A-GRP
               INVALID KEY DISPLAY "G INVALID"
               NOT INVALID KEY DISPLAY "G " A-KEY
           END-READ.
           CLOSE IXA.
           OPEN OUTPUT IXB.
           MOVE "K2" TO B-KEY.
           MOVE "TWO2" TO B-DATA.
           WRITE B-REC INVALID KEY DISPLAY "B W2 INVALID " WS-SB.
           MOVE "K1" TO B-KEY.
           MOVE "ONE1" TO B-DATA.
           WRITE B-REC INVALID KEY DISPLAY "B W1 INVALID " WS-SB.
           MOVE "K1" TO B-KEY.
           MOVE "AGN1" TO B-DATA.
           WRITE B-REC INVALID KEY DISPLAY "B DUP " WS-SB.
           CLOSE IXB.
           OPEN INPUT IXB.
           MOVE "K1" TO B-KEY.
           READ IXB
               INVALID KEY DISPLAY "B R1 INVALID"
               NOT INVALID KEY DISPLAY "B R1 " B-DATA
           END-READ.
           MOVE "K3" TO B-KEY.
           READ IXB
               INVALID KEY DISPLAY "B R3 INVALID " WS-SB
               NOT INVALID KEY DISPLAY "B R3 " B-DATA
           END-READ.
           CLOSE IXB.
           OPEN OUTPUT IXC.
           MOVE "A2" TO C-KEY.
           MOVE "ONE1" TO C-DATA.
           WRITE C-REC INVALID KEY DISPLAY "C W1 INVALID " WS-SC.
           MOVE "A5" TO C-KEY.
           MOVE "TWO2" TO C-DATA.
           WRITE C-REC INVALID KEY DISPLAY "C W2 INVALID " WS-SC.
           MOVE "A3" TO C-KEY.
           MOVE "BAD3" TO C-DATA.
           WRITE C-REC
               INVALID KEY DISPLAY "C SEQ " WS-SC
               NOT INVALID KEY DISPLAY "C OK".
           CLOSE IXC.
           OPEN INPUT IXC.
           READ IXC
               AT END DISPLAY "C END"
               NOT AT END DISPLAY "C " C-KEY " " C-DATA
           END-READ.
           READ IXC
               AT END DISPLAY "C END"
               NOT AT END DISPLAY "C " C-KEY " " C-DATA
           END-READ.
           READ IXC
               AT END DISPLAY "C END " WS-SC
               NOT AT END DISPLAY "C " C-KEY " " C-DATA
           END-READ.
           CLOSE IXC.
           STOP RUN.
