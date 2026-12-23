      *>--- conformance-case
      *> id: pb7730-external-record-name-in-two-programs-85
      *> rules: [1985-SR-IV.4.3.8.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7730. §1985:IV.4.3.8.1 p2: "the same data-name must
      *> not be used as the name of an external record and as the name
      *> of any other external data item described in any program
      *> contained within or containing the program which describes
      *> that external data record". From COBOL-2002 the reach is the
      *> run unit (§2002:8.4.1.1, §2014:8.4.1, §2023:8.4.2.1).
      *> Neither program contains the other, so the 1985 rule does not
      *> reach them: the program translates and runs.
      *> pb7730-external-record-name-in-two-programs is the later
      *> editions' refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7730f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
       END PROGRAM PB7730F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730FB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
       END PROGRAM PB7730FB.
