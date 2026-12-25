      *>--- conformance-case
      *> id: e85-rel-write-from-same-record-area
      *> rules: [1985-GR-VIII.4.9.4-2, 1985-GR-VIII.4.9.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.9.4 GR2: the record released by a successful WRITE
      *> "is no longer available in the record area unless the file-name
      *> associated with record-name-1 is specified in a SAME RECORD AREA
      *> clause", and with the clause it is "also available to the
      *> program as a record of other files referenced in the same SAME
      *> RECORD AREA clause as the associated output file, as well as the
      *> file associated with record-name-1."
      *> GR4, on the FROM phrase: after the WRITE the information in the
      *> area referenced by identifier-1 is available, even though that
      *> in the area referenced by record-name-1 may not be, "except as
      *> specified by the SAME RECORD AREA clause".
      *> R1 and R2 are relative files with one record area. After WRITE
      *> L1 FROM SRC the record is there under both record-names, and SRC
      *> holds its value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DRSR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R1 ASSIGN TO "S7DRSR1.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT R2 ASSIGN TO "S7DRSR2.DAT"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           SAME RECORD AREA FOR R1 R2.
       DATA DIVISION.
       FILE SECTION.
       FD  R1.
       01  L1.
           05 L1-A PIC X(2).
           05 L1-B PIC X(4).
       FD  R2.
       01  L2.
           05 L2-A PIC X(4).
           05 L2-B PIC X(2).
       WORKING-STORAGE SECTION.
       01  SRC PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT R1 R2.
           WRITE L1 FROM SRC INVALID KEY DISPLAY "R1 INVALID".
           DISPLAY "SOURCE " SRC.
           DISPLAY "OWN " L1-A "/" L1-B.
           DISPLAY "OTHER " L2-A "/" L2-B.
           CLOSE R1 R2.
           STOP RUN.
