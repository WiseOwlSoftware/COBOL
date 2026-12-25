      *>--- conformance-case
      *> id: inspect-national-with-alnum-literal
      *> rules: [2002-SR-14.8.21.2-4, 2014-SR-14.9.21.2-4,
      *>    SR-14.9.22.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: inspect-national-with-alnum-literal-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NV PIC N(4) VALUE N"ABAB".
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT NV TALLYING C1 FOR ALL "A".
           DISPLAY "OK".
           STOP RUN.
