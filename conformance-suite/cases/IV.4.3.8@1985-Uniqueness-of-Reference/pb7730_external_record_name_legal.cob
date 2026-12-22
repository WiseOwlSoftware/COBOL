      *>--- conformance-case
      *> id: pb7730_external_record_name_legal
      *> rules: [1985-SR-IV.4.3.8.1-p2, 2014-SR-8.4.1-p3]
      *> accept: [85, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB7730. §1985:IV.4.3.8.1 p2: "the same data-name must
      *> not be used as the name of an external record and as the name
      *> of any other external data item described in any program
      *> contained within or containing the program which describes
      *> that external data record". From COBOL-2002 the reach is the
      *> run unit (§2002:8.4.1.1, §2014:8.4.1, §2023:8.4.2.1).
      *> What the rule leaves legal. The contained program describes
      *> the same external file F and the same external record W: R and
      *> W each name one external data item, which the two programs
      *> share, so the contained program displays MAINMAIN and the
      *> containing one what it moved, FILE and WORK. G and H are
      *> internal files, so their two records Q are internal and a
      *> qualifier tells them apart.
      *> pb7730_external_record_two_data_names is the later editions'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7730hf.dat".
           SELECT G ASSIGN TO "pb7730hg.dat".
           SELECT H ASSIGN TO "pb7730hh.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
       01 R PIC X(4).
       FD G.
       01 Q PIC X(4).
       FD H.
       01 Q PIC X(4).
       WORKING-STORAGE SECTION.
       01 W PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F G H.
           MOVE "GGGG" TO Q OF G.
           MOVE "HHHH" TO Q OF H.
           MOVE "MAIN" TO R W.
           CALL "PB7730HI".
           DISPLAY Q OF G Q OF H.
           DISPLAY R.
           DISPLAY W.
           CLOSE F G H.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730HI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7730hf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 W PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       P1.
           DISPLAY R W.
           MOVE "FILE" TO R.
           MOVE "WORK" TO W.
           EXIT PROGRAM.
       END PROGRAM PB7730HI.
       END PROGRAM PB7730H.
