      *>--- conformance-case
      *> id: report-multiple-file-reel-relative-member-85-control
      *> rules: [1985-GR-XIII.4.5.4-13]
      *> accept: [85]
      *> requires: [A.4.11, multiple-file-tape-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of report-multiple-file-reel-relative-member-85,
      *> which marks the same places: F2 is a sequential file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3MFR-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "A3MFRA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "A3MFRB.DAT"
<<             ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS F1 POSITION 1
               F2 POSITION 2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS RP.
       FD  F2.
       01  F2-R PIC X(4).
       REPORT SECTION.
       RD  RP.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02 COLUMN NUMBER IS 1 PIC X(3) VALUE "ONE".
       PROCEDURE DIVISION.
       P1.
<<         OPEN OUTPUT F1.
           INITIATE RP.
           GENERATE DTL.
           TERMINATE RP.
           CLOSE F1.
           DISPLAY "WRITTEN".
           STOP RUN.
