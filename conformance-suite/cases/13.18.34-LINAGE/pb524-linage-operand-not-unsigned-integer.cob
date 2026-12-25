      *>--- conformance-case
      *> id: pb524-linage-operand-not-unsigned-integer
      *> rules: [SR-13.18.34.3-2, 2014-SR-13.18.34.2-2,
      *>    2002-SR-13.16.32.2-1, 1985-SR-VII.3.7.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb524-linage-operand-not-unsigned-integer-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      * §2023:13.18.34.3 SR2: "Data-name-1, data-name-2, data-name-3, and
      * data-name-4 shall reference elementary unsigned numeric integer
      * data items." (§2002:13.16.32.2 SR1 and §2014:13.18.34.2 SR2
      * require the same.)
      * This leg (numeric): the operand is an alphanumeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB524N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb524n1.prt".
       DATA DIVISION.
       FILE SECTION.
<<     FD LPF LINAGE IS PG-SIZE LINES.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 PG-SIZE PIC X(3) VALUE "007".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CLOSE LPF.
           STOP RUN.
