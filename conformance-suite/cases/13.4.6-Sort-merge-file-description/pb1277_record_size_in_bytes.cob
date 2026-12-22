*>--- conformance-case
*> id: pb1277_record_size_in_bytes
*> rules: [GR-13.4.6.4-1, GR-13.18.43.4-1, GR-13.18.43.4-3, GR-13.18.43.4-4, GR-13.18.43.4-5,
*>    GR-13.18.43.4-8, GR-13.18.43.4-9, 2002-GR-13.16.41.3-1, 2002-GR-13.16.41.3-4,
*>    2002-GR-13.16.41.3-5, 2014-DOC-A.1-128, 2014-GR-13.4.5.3-1,
*>    2014-GR-13.18.43.3-1, 2014-GR-13.18.43.3-4, 2014-GR-13.18.43.3-9,
*>    2014-GR-13.18.43.3-3]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB1277 -- a record's size is counted in BYTES, never in character
      *> positions. Until PB1277 the minimum and maximum record sizes were summed
      *> from the carrier's character positions, so a national position (two bytes,
      *> determination D-N1) counted once, and the minimum re-summed each USAGE BIT
      *> leaf as a byte of its own: legal source was refused (FN, SN below), a
      *> national file accepted records half its size (FV), and the bit record had
      *> minimum 2 over maximum 1, so no WRITE of it could succeed (FB).
      *>
      *> RULES (each run through scripts/spec/cite.py --check) --
      *>   13.18.43.4 GR3  "the number of bytes required to store the logical record,
      *>                   regardless of the types of characters used".
      *>   13.18.43.4 GR4  "the record size includes the entire byte in which that
      *>                   data item ends".
      *>   13.18.43.4 GR8, GR9, GR10 -- the unstated minimum and maximum are "the
      *>                   least" / "the greatest number of bytes described for a
      *>                   record in that file".
      *>   13.18.43.4 GR14 a) a record to be written outside [integer-2, integer-3]
      *>                   makes the WRITE unsuccessful: I-O status 44 (9.1.13.7 4)).
      *>   13.4.6.4 GR1    "The number of characters is specified in terms of bytes"
      *>                   -- the same rule for a sort-merge file description entry.
      *>
      *> DERIVATION -- (every item is alphanumeric or bit, so no size rests on the
      *> implementor's national encoding; an alphanumeric character is one byte)
      *>   FN   RN = PIC X(10) + PIC X(10) = 20 bytes, inside FROM 16 TO 40
      *>        (13.18.43.3 SR4), so the program compiles; WRITE RN: FN=00.
      *>   FV   RV = PIC X(20) = 20 bytes; no FROM/TO, so min = max = 20 (GR9/GR10).
      *>        L=20: FV20=00. L=12 is below 20: FV12=44, written last, its
      *>        USE procedure ending the run unit (what follows a critical
      *>        status the procedure returns from is the implementor's).
      *>   FB   RB = two PIC 1(3) USAGE BIT items = 6 bits, so 1 byte (GR4); min =
      *>        max = 1. LB=1: FB1=00. (LB=2, above 1, is
      *>        pb1277_record_size_bit_byte_max.)
      *>   FA   FA-X (15 bytes) and FA-N (PIC X(20)) are implicit redefinitions of
      *>        the same area (13.18.33.4 GR3), whose implied Format 1 size is the
      *>        LARGEST record, 20 bytes (13.18.43.4 GR5 a). FA-N written, then read
      *>        back over ALL "Z": the whole record is made available,
      *>        FA=00 FA-N=[ABCDEFGHIJKLMNOPQRST].
      *>   SN   SNR = PIC X(6) + PIC X(2) = 8 bytes, inside FROM 6 TO 8, and the
      *>        key NK (6 bytes) lies within the first 6 bytes (14.9.40.3 SR6 g),
      *>        so the program compiles; two records released, both returned:
      *>        SORTED=2. The output procedure is RET-SN THRU RET-SN-EXIT, so
      *>        its AT END GO TO stays in it and reaches the return mechanism
      *>        after RET-SN-EXIT (14.9.40.4 GR14), which resumes after the
      *>        SORT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1277RB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FN ASSIGN TO "pb1277rb1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT FV ASSIGN TO "pb1277rb2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT FB ASSIGN TO "pb1277rb3.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT FA ASSIGN TO "pb1277rb5.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT SN ASSIGN TO "pb1277rb4.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  FN RECORD IS VARYING IN SIZE FROM 16 TO 40 CHARACTERS.
       01  RN.
           05 RN-A PIC X(10).
           05 RN-C PIC X(10).
       FD  FV RECORD IS VARYING IN SIZE DEPENDING ON L.
       01  RV PIC X(20).
       FD  FB RECORD IS VARYING IN SIZE DEPENDING ON LB.
       01  RB.
           05 RB-1 PIC 1(3) USAGE BIT.
           05 RB-2 PIC 1(3) USAGE BIT.
       FD  FA.
       01  FA-X PIC X(15).
       01  FA-N PIC X(20).
       SD  SN RECORD IS VARYING IN SIZE FROM 6 TO 8 CHARACTERS.
       01  SNR.
           05 NK PIC X(6).
           05 NT PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  L PIC 99.
       01  LB PIC 99.
       01  N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FV.
       SIZE-ERR-P.
           DISPLAY "FV12=" FS
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN.
           OPEN OUTPUT FN
           MOVE "ABCDEFGHIJ" TO RN-A
           MOVE "KLMNOPQRST" TO RN-C
           WRITE RN
           DISPLAY "FN=" FS
           CLOSE FN
           OPEN OUTPUT FV
           MOVE "ABCDEFGHIJKLMNOPQRST" TO RV
           MOVE 20 TO L
           WRITE RV
           DISPLAY "FV20=" FS
           OPEN OUTPUT FB
           MOVE B"101" TO RB-1
           MOVE B"010" TO RB-2
           MOVE 1 TO LB
           WRITE RB
           DISPLAY "FB1=" FS
           CLOSE FB
           OPEN OUTPUT FA
           MOVE "ABCDEFGHIJKLMNOPQRST" TO FA-N
           WRITE FA-N
           CLOSE FA
           OPEN INPUT FA
           MOVE ALL "Z" TO FA-N
           READ FA
           DISPLAY "FA=" FS " FA-N=[" FA-N "]"
           CLOSE FA
           SORT SN ON ASCENDING KEY NK
               INPUT PROCEDURE IS REL-SN
               OUTPUT PROCEDURE IS RET-SN THRU RET-SN-EXIT
           DISPLAY "SORTED=" N
           MOVE 12 TO L
           WRITE RV
           DISPLAY "NOT REACHED"
           STOP RUN.
       REL-SN.
           MOVE "BB" TO NT
           MOVE "BBBBBB" TO NK
           RELEASE SNR
           MOVE "AAAAAA" TO NK
           RELEASE SNR.
       RET-SN.
           RETURN SN AT END GO TO RET-SN-EXIT END-RETURN
           ADD 1 TO N
           GO TO RET-SN.
       RET-SN-EXIT.
           EXIT.
