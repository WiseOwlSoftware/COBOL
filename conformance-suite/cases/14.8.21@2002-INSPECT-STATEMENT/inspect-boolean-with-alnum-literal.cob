      *>--- conformance-case
      *> id: inspect-boolean-with-alnum-literal
      *> rules: [2002-SR-14.8.21.2-4, 2014-SR-14.9.21.2-4,
      *>    SR-14.9.22.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: inspect-boolean-with-alnum-literal-control
      *>---
      *> The leg of §2002:14.8.21.2 SR4, §2014:14.9.21.2 SR4,
      *> §2023:14.9.22.3 SR4: identifier-1 is of class boolean and
      *> literal-1 is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPBOO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BV PIC 1(4) VALUE B"1010".
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT BV TALLYING C1 FOR ALL "1".
           DISPLAY "DONE".
           STOP RUN.
