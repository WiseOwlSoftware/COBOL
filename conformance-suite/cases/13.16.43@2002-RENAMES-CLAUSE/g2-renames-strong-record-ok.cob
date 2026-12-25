      *>--- conformance-case
      *> id: g2-renames-strong-record-ok
      *> rules: [SR-13.18.45.3-8, 2014-SR-13.18.45.2-8,
      *>    2002-SR-13.16.43.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-renames-strong-record: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2F4A977F0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF.
           05 S1 PIC X(4).
           05 S2 PIC X(4).
       01  R2 TYPE ST.
       66  X1 RENAMES S1 OF R2 THRU S2 OF R2.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
