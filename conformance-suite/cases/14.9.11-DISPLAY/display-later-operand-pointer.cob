      *>--- conformance-case
      *> id: display-later-operand-pointer
      *> rules: [SR-14.9.11.3-1, 2014-SR-14.9.10.2-1,
      *>    2002-SR-14.8.10.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: display-later-operand-pointer-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.11.3 SR1 (§2014:14.9.10.2 SR1, §2002:14.8.10.2
      *> SR1): "Identifier-1 shall not reference a data item of class"
      *> object or pointer. The first operand of the marked line is
      *> alphanumeric, the second a pointer. Fails if only the first
      *> operand is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISLOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X PIC X(3) VALUE "ABC".
       01 Y PIC X(3) VALUE "DEF".
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY X P
           STOP RUN.
