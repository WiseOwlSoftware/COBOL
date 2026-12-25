      *>--- conformance-case
      *> id: pb8318_record_key_after_bit_items
      *> rules: [GR-12.4.5.12.4-1, GR-8.5.1.6.3-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the device form of a boolean or national item in DISPLAY
      *> is the implementor's (§2023:14.9.11.4 GR1).
      *>
      *> kb/Work PB8318: a record key that follows usage bit items.
      *>
      *> ISO 12.4.5.12.4 GR1: "The RECORD KEY clause specifies the prime
      *> record key for the file". 8.5.1.6.3 packs FB and FC into one byte and
      *> the four occurrences of FT into another, so K is the second and
      *> third characters of the record and K2 the fifth. A key taken from
      *> where it would be if each bit item had a byte of its own is a part of
      *> FT and K2, or lies past the record: the second WRITE or a READ then
      *> finds another record or none.
      *>
      *> The third WRITE repeats the key K2, which is status 22; a READ of a
      *> key no record has is 23; the end of the file is 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8318RK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P8318K1" ORGANIZATION INDEXED
               ACCESS DYNAMIC RECORD KEY K
               ALTERNATE RECORD KEY K2 WITH DUPLICATES
               FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR.
          05 FB PIC 1(4) USAGE BIT.
          05 FC PIC 1(4) USAGE BIT.
          05 K PIC XX.
          05 FT PIC 1(2) USAGE BIT OCCURS 4.
          05 K2 PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE B"0101" TO FB. MOVE B"1010" TO FC. MOVE "K2" TO K.
           MOVE B"01" TO FT (1) FT (2) FT (3) FT (4).
           MOVE "E" TO K2. WRITE FR. DISPLAY "1 " FS.
           MOVE B"1010" TO FC. MOVE B"01" TO FT (1) FT (2) FT (3).
           MOVE B"0001" TO FB. MOVE "K1" TO K.
           MOVE B"10" TO FT (4). MOVE "D" TO K2.
           WRITE FR. DISPLAY "2 " FS.
           MOVE "K2" TO K. MOVE "Z" TO K2.
           WRITE FR INVALID KEY DISPLAY "3 DUPLICATE " FS.
           CLOSE F. OPEN I-O F.
           MOVE "K2" TO K. READ F KEY IS K INVALID KEY DISPLAY "?".
           DISPLAY "4 " FS " " FB FC " " K " " FT (4) " " K2.
           MOVE "D" TO K2. READ F KEY IS K2 INVALID KEY DISPLAY "?".
           DISPLAY "5 " FS " " FB FC " " K " " FT (4) " " K2.
           MOVE "K3" TO K.
           READ F KEY IS K INVALID KEY DISPLAY "6 NONE " FS.
           MOVE LOW-VALUE TO K. START F KEY IS > K.
           READ F NEXT. DISPLAY "7 " FS " " K " " K2.
           READ F NEXT. DISPLAY "8 " FS " " K " " K2.
           READ F NEXT AT END DISPLAY "9 END " FS.
           MOVE "K1" TO K. DELETE F INVALID KEY DISPLAY "?".
           DISPLAY "10 " FS.
           READ F KEY IS K INVALID KEY DISPLAY "11 NONE " FS.
           CLOSE F.
           STOP RUN.
