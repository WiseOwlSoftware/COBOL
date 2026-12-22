*>--- conformance-case
*> id: pb1173-sort-file-key-pointer
*> rules: [SR-14.9.40.3-6,
*>    2002-SR-14.8.36.2-6, 2014-SR-14.9.36.2-6]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB1173 — A FILE SORT KEY OF CLASS POINTER IS THE SOURCE'S ERROR, NOT THE COMPILER'S GAP.
      *>   cite.py --check 14.9.40.3 "Key data items shall not be of the class boolean, message-tag, object, or
      *>     pointer." -> OK §2023:14.9.40.3 SR6c
      *> SPR is a level-1 USAGE POINTER record (the only place a pointer may be declared in an SD, §2023:13.18.60.3 SR14).
      *> A record with a pointer leaf has no image the sort store can hold, which the binder used to answer first
      *> (a COBOL1756 deferral that aborted the run unit) — hiding that the KEY is illegal at every edition.
      *> The key rules are asked of the key phrase before the record's image is.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
      *> The SD record is one USAGE POINTER, which this implementation gives 8 bytes (DataItem.PointerByteWidth; the size
      *> is the implementor's, 13.18.60.4 GR23), so the USING and GIVING records are X(8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173FP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173fp.tmp".
           SELECT IN1 ASSIGN TO "pb1173fpi.dat".
           SELECT OU1 ASSIGN TO "pb1173fpo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SPR USAGE POINTER.
       FD IN1.
       01 IR PIC X(8).
       FD OU1.
       01 OR1 PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY SPR USING IN1 GIVING OU1
           STOP RUN.
