      *>--- conformance-case
      *> id: GR-8_3_1-p2
      *> rules: [GR-8.3.1-p1, GR-8.3.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.1: A-B is one character-string, A - B three.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 1.
       01 A-B PIC 9 VALUE 7.
       01 X PIC 9.
       01 Y PIC 9.
       01  X-E PIC X.
       01  Y-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE X = A-B
           COMPUTE Y = A - B
           MOVE X TO X-E
           DISPLAY X-E
           MOVE Y TO Y-E
           DISPLAY Y-E
           STOP RUN.
