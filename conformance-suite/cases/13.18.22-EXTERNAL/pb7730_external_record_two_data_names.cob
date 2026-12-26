      *>--- conformance-case
      *> id: pb7730_external_record_two_data_names
      *> rules: [GR-13.18.22.4-5, 2014-SR-8.4.1-p3, 2014-FMT-13.16.1,
      *>    2014-FMT-13.4.4.1, GR-13.18.22.4-4, 2002-GR-13.16.20.3-3,
      *>    2014-GR-13.18.22.3-3, GR-8.3.2.2-p8,
      *>    2002-SR-8.3.1.1.1-L3.2, SR-8.3.2.2-L3.2,
      *>    2014-SR-8.3.1.1.1-L3.2, GR-8.3.2.2-p10,
      *>    2014-GR-8.3.1.1.1-p10, 2002-GR-8.3.1.1.1-p10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7730. §2002:8.4.1.1: "the same data-name shall not
      *> be used as the name of an external record and as the name of
      *> any other external data item described in the run unit";
      *> §2014:8.4.1 and §2023:8.4.2.1 say the same of "the same name".
      *> The legal side. The AS literal is the externalized name of the
      *> file connector or the record (§2002:13.16.20.3 GR3,
      *> §2014:13.18.22.3 GR3, §2023:13.18.22.4 GR5), so F and G are
      *> one external file, its record R is one external record in both
      *> programs, and A and B are two names of one external record: no
      *> name stands for two external items, and the second program
      *> displays what the first moved and changes it. K and L are
      *> internal files, whose records Q a qualifier tells apart. The
      *> refusals: pb7730-external-files-one-record-name,
      *> pb7730-external-record-name-in-two-programs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730J.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7730jf.dat".
           SELECT K ASSIGN TO "pb7730jk.dat".
           SELECT L ASSIGN TO "pb7730jl.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL AS "XF7730".
       01 R PIC X(4).
       FD K.
       01 Q PIC X(4).
       FD L.
       01 Q PIC X(4).
       WORKING-STORAGE SECTION.
       01 A PIC X(4) EXTERNAL AS "XW7730".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F K L.
           MOVE "KKKK" TO Q OF K.
           MOVE "LLLL" TO Q OF L.
           MOVE "FMN1" TO R.
           MOVE "WMN1" TO A.
           CALL "PB7730JB".
           DISPLAY R A.
           DISPLAY Q OF K Q OF L.
           CLOSE F K L.
           STOP RUN.
       END PROGRAM PB7730J.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730JB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "pb7730jf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD G IS EXTERNAL AS "XF7730".
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 B PIC X(4) EXTERNAL AS "XW7730".
       PROCEDURE DIVISION.
       P1.
           DISPLAY R B.
           MOVE "FSB2" TO R.
           MOVE "WSB2" TO B.
           GOBACK.
       END PROGRAM PB7730JB.
