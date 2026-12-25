      *>--- conformance-case
      *> id: pb8318_bit_table_extent_in_records
      *> rules: [GR-13.18.44.4-1, GR-13.18.44.4-2, GR-8.5.1.6.3-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the bits of an alphanumeric character depend on the
      *> implementor's coded character set (§2023:8.1.3.2 GR1).
      *>
      *> kb/Work PB8318: the extent of a bit table that redefines an item of a
      *> file record: indexed, sequential and sort files.
      *>
      *> ISO 13.18.44.4 GR1 states the storage association in bits: it
      *> "continues over an area sufficient to contain the number of bits
      *> required by the data item referenced by the subject of the entry".
      *> 8.5.1.6.3 aligns a bit item that follows one of its level "at the
      *> next bit position in storage", so the occurrences of
      *> PIC 1(4) USAGE BIT OCCURS 2 are the 8 bits of one character, and the
      *> item after the redefined one starts at the next character.
      *>
      *> The record of F is 5 characters: 8 bits, the key at characters 2 and
      *> 3, FX and FA. A longer image fails its WRITE and its READ, and a key
      *> taken from a wrong place loses the order.
      *>
      *> "Z" is 01011010: its last pair made 11 is "[", its second half made
      *> 0101 is "U". SB (8) is the last bit of the third character: y 1, x 0,
      *> z 0. The first SORT is ascending on the second character (a, b, c),
      *> the second descending on the fourth (3, 2, 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8318FI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P8318F1" ORGANIZATION INDEXED
               ACCESS DYNAMIC RECORD KEY K FILE STATUS FS.
           SELECT Q ASSIGN TO "P8318F2" FILE STATUS FS.
           SELECT S ASSIGN TO "P8318F3".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR.
          05 FB PIC 1 USAGE BIT OCCURS 8.
          05 K PIC XX.
          05 FX PIC X.
          05 FBT REDEFINES FX PIC 1(2) USAGE BIT OCCURS 4.
          05 FA PIC X.
       FD Q.
       01 QR.
          05 QX PIC X.
          05 QB REDEFINES QX PIC 1(4) USAGE BIT OCCURS 2.
          05 QA PIC X.
       SD S.
       01 SR.
          05 S1 PIC 1(4) USAGE BIT.
          05 S2 PIC 1(4) USAGE BIT.
          05 SK PIC X.
          05 SX PIC X.
          05 SB REDEFINES SX PIC 1 USAGE BIT OCCURS 8.
          05 SA PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 W PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F. DISPLAY "O " FS.
           MOVE "ZK2xE" TO FR. WRITE FR. DISPLAY FS.
           MOVE "YK1ZF" TO FR. MOVE B"11" TO FBT (4).
           DISPLAY "[" FR "]" FUNCTION LENGTH (FR). WRITE FR. DISPLAY FS.
           CLOSE F. OPEN I-O F.
           MOVE "K2" TO K. READ F KEY IS K INVALID KEY DISPLAY "INV".
           DISPLAY FS "[" FR "]" FA.
           MOVE LOW-VALUE TO K. START F KEY > K. DISPLAY FS.
           READ F NEXT INTO W. DISPLAY FS "[" W "]" FBT (4).
           READ F NEXT. DISPLAY FS "[" FR "]".
           READ F NEXT AT END DISPLAY "END " FS.
           CLOSE F.
           OPEN OUTPUT Q. MOVE "ZQ" TO QR. MOVE B"0101" TO QB (2).
           WRITE QR. MOVE "ab" TO QR. WRITE QR. DISPLAY FS. CLOSE Q.
           OPEN INPUT Q. READ Q. DISPLAY "[" QR "]" QA QB (1).
           READ Q. DISPLAY "[" QR "]". READ Q AT END DISPLAY FS.
           CLOSE Q.
           SORT S ON ASCENDING KEY SK
               INPUT PROCEDURE IP OUTPUT PROCEDURE OP.
           SORT S ON DESCENDING KEY SA
               INPUT PROCEDURE IP OUTPUT PROCEDURE OP.
           STOP RUN.
       IP. MOVE "Zcz1" TO SR. RELEASE SR.
           MOVE "Yay3" TO SR. RELEASE SR.
           MOVE "Xbx2" TO SR. RELEASE SR.
       OP. RETURN S AT END EXIT PARAGRAPH END-RETURN
           DISPLAY SR SB (8) SA. GO TO OP.
