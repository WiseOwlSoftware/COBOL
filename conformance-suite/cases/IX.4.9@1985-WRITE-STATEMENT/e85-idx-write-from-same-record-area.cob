      *>--- conformance-case
      *> id: e85-idx-write-from-same-record-area
      *> rules: [1985-GR-IX.4.9.4-4, 1985-GR-IX.4.9.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.9.4 GR4, on the FROM phrase of the WRITE statement:
      *> after the WRITE the information in the area referenced by
      *> identifier-1 is available, even though that in the area
      *> referenced by record-name-1 may not be, "except as specified by
      *> the SAME RECORD AREA clause"; GR2 gives that clause's effect:
      *> the record is available as a record of each file of the clause.
      *> X1 and X2 are indexed files with one record area. After WRITE R1
      *> FROM SRC the record is there under both record-names, and SRC
      *> holds its value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DXSR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X1 ASSIGN TO "S7DXSR1.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K1.
           SELECT X2 ASSIGN TO "S7DXSR2.DAT"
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
           05 K2 PIC X(4).
           05 V2 PIC X(2).
       WORKING-STORAGE SECTION.
       01  SRC PIC X(6) VALUE "K1BODY".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT X1 X2.
           WRITE R1 FROM SRC INVALID KEY DISPLAY "X1 INVALID".
           DISPLAY "SOURCE " SRC.
           DISPLAY "OWN " K1 "/" V1.
           DISPLAY "OTHER " K2 "/" V2.
           CLOSE X1 X2.
           STOP RUN.
