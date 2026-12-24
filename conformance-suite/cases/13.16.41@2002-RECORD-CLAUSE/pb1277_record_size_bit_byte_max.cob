*>--- conformance-case
*> id: pb1277_record_size_bit_byte_max
*> rules: [GR-13.18.43.4-4, 2002-GR-13.16.41.3-4]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB1277 -- a record of bit items is sized in whole bytes.
      *> §2002:13.16.41.3 GR4: "the record size includes the entire byte in which that data item
      *> ends". RB is two PIC 1(3) USAGE BIT items, 6 bits, so 1 byte, and with no FROM/TO the
      *> minimum and the maximum are both that 1 byte. LB=1: FB1=00. LB=2 is above the maximum,
      *> so the WRITE is unsuccessful with I-O status 44, and its USE procedure shows it and ends
      *> the run unit. (Summed per item, the minimum came out as 2 over a maximum of 1.)
      *> §2023:13.18.43.4 GR4 keeps the rule. Fails if the size of the record is more or less than the one
      *> byte its six bits end in.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1277BB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "pb1277bb.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  FB RECORD IS VARYING IN SIZE DEPENDING ON LB.
       01  RB.
           05 RB-1 PIC 1(3) USAGE BIT.
           05 RB-2 PIC 1(3) USAGE BIT.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  LB PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FB.
       SIZE-ERR-P.
           DISPLAY "FB2=" FS
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN.
           OPEN OUTPUT FB
           MOVE B"101" TO RB-1
           MOVE B"010" TO RB-2
           MOVE 1 TO LB
           WRITE RB
           DISPLAY "FB1=" FS
           MOVE 2 TO LB
           WRITE RB
           DISPLAY "NOT REACHED"
           STOP RUN.
