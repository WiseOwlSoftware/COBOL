      *>--- conformance-case
      *> id: 2002-GR-9_1_6-p1
      *> rules: [2002-GR-9.1.6-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: The expected 39 requires OPEN INPUT of relative G
      *> to detect that the physical file was created as sequential. The
      *> text lets the implementor choose which fixed attributes OPEN
      *> validates, so GnuCOBOL's successful OPEN (00) is
      *> conforming. The portable test is
      *> a_later_open_leaves_the_record_size_of_the_file.
      *> §2002:9.1.6 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T9106.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "T9106.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT G ASSIGN TO "T9106.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(5).
       FD G.
       01 RG PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "ABCDE" TO R
           WRITE R
           CLOSE F
           OPEN INPUT G
           DISPLAY WS-ST
           STOP RUN.
