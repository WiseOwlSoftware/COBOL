      *>--- conformance-case
      *> id: g2-renames-strong-object-ok
      *> rules: [2002-SR-13.16.43.2-7, 2014-SR-13.18.45.2-8,
      *>    SR-13.18.45.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-renames-strong-object: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2C616B551.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 S1 PIC X(8).
           05 OB USAGE OBJECT REFERENCE.
           05 S2 PIC X(8).
       01  R2 TYPE ST.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
