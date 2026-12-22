      *>--- conformance-case
      *> id: pb7730-external-files-in-nested-programs
      *> rules: [1985-SR-IV.4.3.8.1-p2, 2002-SR-8.4.1.1-p3,
      *>    SR-8.4.2.1-p3]
      *> source-format: fixed
      *>---
      *> kb/Work PB7730. §1985:IV.4.3.8.1 p2: "the same data-name must
      *> not be used as the name of an external record and as the name
      *> of any other external data item described in any program
      *> contained within or containing the program which describes
      *> that external data record". From COBOL-2002 the reach is the
      *> run unit (§2002:8.4.1.1, §2014:8.4.1, §2023:8.4.2.1).
      *> PB7730D and the program it contains each describe an external
      *> file with a record R, and the files are two: no reference is
      *> ambiguous, and each program's R is another area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7730df.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       P1.
           CALL "PB7730DI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730DI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "pb7730dg.dat".
       DATA DIVISION.
       FILE SECTION.
       FD G IS EXTERNAL.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       P1.
           EXIT PROGRAM.
       END PROGRAM PB7730DI.
       END PROGRAM PB7730D.
