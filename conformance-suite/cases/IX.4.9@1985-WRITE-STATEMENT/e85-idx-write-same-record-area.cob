      *>--- conformance-case
      *> id: e85-idx-write-same-record-area
      *> rules: [1985-GR-IX.4.9.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.9.4 GR2: the logical record released by a
      *> successful WRITE is no longer available in the record area
      *> "unless the file-name associated with record-name-1 is
      *> specified in a SAME RECORD AREA clause. The logical record is
      *> also available to the program as a record of other files
      *> referenced in the same SAME RECORD AREA clause as the
      *> associated output file, as well as the file associated with
      *> record-name-1." After the WRITE of the record of X1 both
      *> record-names hold it. A compiler that clears the area, or
      *> gives X2 an area of its own, shows another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A27.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X1 ASSIGN TO "E85A27A.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K1.
           SELECT X2 ASSIGN TO "E85A27B.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K2.
       I-O-CONTROL.
           SAME RECORD AREA FOR X1 X2.
       DATA DIVISION.
       FILE SECTION.
       FD  X1.
       01  R1.
           05 K1 PIC X(2).
           05 V1 PIC X(4).
       FD  X2.
       01  R2.
           05 K2 PIC X(2).
           05 V2 PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT X1 X2.
           MOVE "K1BODY" TO R1.
           WRITE R1 INVALID KEY DISPLAY "X1 INVALID".
           DISPLAY "OWN " K1 "/" V1.
           DISPLAY "OTHER " K2 "/" V2.
           CLOSE X1 X2.
           STOP RUN.
