      *>--- conformance-case
      *> id: pb1190_varying_advancing_bounds-max-indexed-use-85
      *> rules: [1985-GR-IX.4.9.4-8, 1985-GR-IX.1.3.4-L2.5,
      *>     1985-GR-IX.1.3.4-5]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The larger-than-the-largest half of
      *> §1985:IX.4.9.4 GR8 for an indexed file; its sibling
      *> pb1190_varying_advancing_bounds-use-85 is the smaller half.
      *> GR8: "must not be larger than the largest or smaller than the
      *> smallest number of character positions allowed by the RECORD
      *> IS VARYING clause" ... "the execution of the WRITE statement
      *> is unsuccessful, the WRITE operation does not take place, the
      *> content of the record area is unaffected and the I-O status
      *> ... is set to a value indicating the cause of the condition"
      *> (44, §1985:IX.1.3.4 GRL2.5d.1). A WRITE of 12 characters (the
      *> largest the VARYING clause allows) succeeds (00); one of 13 is
      *> larger than the largest, so it is unsuccessful with 44, the
      *> one critical status of the run, shown by the USE procedure of
      *> VF with the record area unchanged. The procedure ends the run
      *> unit with STOP RUN (§1985:IX.1.3.4 p3 leaves what follows it
      *> to the implementor). The key K002 is new, so no other status
      *> (22) applies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688821.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "PB688821.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS V-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  VF
           RECORD IS VARYING IN SIZE FROM 5 TO 12 CHARACTERS
               DEPENDING ON VL.
       01  V-REC.
           05  V-KEY   PIC X(4).
           05  V-DATA  PIC X(8).
       WORKING-STORAGE SECTION.
       01  ST          PIC XX.
       01  VL          PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON VF.
       VF-ERR-P.
           DISPLAY "USE " ST " " V-REC.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       M-1.
           OPEN OUTPUT VF.
           MOVE "K001AAAAAAAA" TO V-REC.
           MOVE 12 TO VL.
           WRITE V-REC INVALID KEY DISPLAY "W1 INVALID".
           DISPLAY "W1 " ST.
           MOVE "K002DDDDDDDD" TO V-REC.
           MOVE 13 TO VL.
           WRITE V-REC.
           STOP RUN.
