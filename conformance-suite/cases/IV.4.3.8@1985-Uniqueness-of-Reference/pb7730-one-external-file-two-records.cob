      *>--- conformance-case
      *> id: pb7730-one-external-file-two-records
      *> rules: [1985-SR-IV.4.3.8.1-p2, 2002-SR-8.4.1.1-p3,
      *>    2014-SR-8.4.1-p3, SR-8.4.2.1-p3]
      *> source-format: fixed
      *>---
      *> kb/Work PB7730. §1985:IV.4.3.8.1 p2: "the same data-name must
      *> not be used as the name of an external record and as the name
      *> of any other external data item described in any program
      *> contained within or containing the program which describes
      *> that external data record". From COBOL-2002 the reach is the
      *> run unit (§2002:8.4.1.1, §2014:8.4.1, §2023:8.4.2.1).
      *> The two record description entries of F describe two external
      *> data items, both named R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7730cf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
       01 R PIC X(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
       END PROGRAM PB7730C.
