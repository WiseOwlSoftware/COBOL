*>--- conformance-case
*> id: pb1173-merge-key-pointer
*> rules: [SR-14.9.24.3-4, 2014-SR-14.9.23.2-4, 2002-SR-14.8.23.2-4]
*> source-format: free
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1173-merge-key-pointer-control
*>---
      *> kb/Work PB1173 — A MERGE KEY OF CLASS POINTER IS REFUSED BY §2023:14.9.24.3 SR4c.
      *>   cite.py --check 14.9.24.3 "Key data items shall not be of the class boolean, message-tag, object, or
      *>     pointer." -> OK §2023:14.9.24.3 SR4c
      *> The MERGE twin of negative/pb1173-sort-file-key-pointer: SPR is a level-1 USAGE POINTER record of the SD, and
      *> the key rule is asked before the record's image is.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
      *> The SD record is one USAGE POINTER, which this implementation gives 8 bytes (DataItem.PointerByteWidth; the size
      *> is the implementor's, 13.18.60.4 GR23), so the USING and GIVING records are X(8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173MP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173mp.tmp".
           SELECT MI1 ASSIGN TO "pb1173mp1.dat".
           SELECT MI2 ASSIGN TO "pb1173mp2.dat".
           SELECT MO1 ASSIGN TO "pb1173mpo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SPR USAGE POINTER.
       01 SPK PIC 9(8).
       FD MI1.
       01 M1R PIC X(8).
       FD MI2.
       01 M2R PIC X(8).
       FD MO1.
       01 MOR PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT MI1 MI2
           CLOSE MI1 MI2
           MERGE SW ASCENDING KEY SPR USING MI1 MI2 GIVING MO1  *> <<
           STOP RUN.
