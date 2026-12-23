      *>--- conformance-case
      *> id: pb7730-external-file-and-storage-record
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
      *> R is the record of the external file F and an external record
      *> of the working-storage section, two external data items. No
      *> statement refers to R: the declarations break the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7730bf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 R PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
       END PROGRAM PB7730B.
