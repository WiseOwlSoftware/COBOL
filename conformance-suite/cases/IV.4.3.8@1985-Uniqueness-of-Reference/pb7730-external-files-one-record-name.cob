      *>--- conformance-case
      *> id: pb7730-external-files-one-record-name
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
      *> The records of an external file are external, and a record is
      *> a data item (the 1985 glossary: "The most inclusive data
      *> item"), so R names two external data items. Every reference is
      *> qualified: the rule is about the names. Two internal files may
      *> each have a record R (pb7730_external_record_name_legal).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7730af.dat".
           SELECT G ASSIGN TO "pb7730ag.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
       01 R PIC X(4).
       FD G IS EXTERNAL.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F G.
           MOVE "FFFF" TO R OF F.
           MOVE "GGGG" TO R OF G.
           CLOSE F G.
           STOP RUN.
       END PROGRAM PB7730A.
