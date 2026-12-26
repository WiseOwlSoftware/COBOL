      *>--- conformance-case
      *> id: pb4305-inspect-converting-to-all-at-85-control
      *> rules: [1985-SR-VI.6.18.3-3, 1985-SR-VI.6.18.3-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb4305-inspect-converting-to-all-at-85: literal-5
      *> is a nonnumeric literal of the size of literal-4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NICC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "ABCAB".
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT S CONVERTING "AB" TO "ZZ".
           DISPLAY S.
           STOP RUN.
