      *>--- conformance-case
      *> id: open_shared_with_read_only
      *> rules: [GR-14.9.27.4-4, GR-14.9.27.4-22]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.4 GR4, table 19 (§2002:14.8.26.3, table 20):
      *> where another file connector has the file open with sharing
      *> with read only, or the open request shares with read only
      *> itself, an OPEN INPUT of the one beside an OPEN INPUT of the
      *> other is a normal open and an OPEN I-O is not.
      *> FA and FB are two connectors of one file. L1 and L2: FA is
      *> open for input with sharing with read only. L3 and L4: the
      *> request of FB shares with read only, against FA open for
      *> input and for I-O with sharing with all other. An
      *> unsuccessful open has the I-O status 61, whose exception
      *> condition is not fatal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNSHRO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "opnshro.dat"
               LOCK MODE IS AUTOMATIC FILE STATUS IS SA.
           SELECT FB ASSIGN TO "opnshro.dat"
               LOCK MODE IS AUTOMATIC FILE STATUS IS SB.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 FA-R PIC X(4).
       FD FB.
       01 FB-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 SA PIC XX VALUE "??".
       01 SB PIC XX VALUE "??".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FA
           MOVE "ONE" TO FA-R
           WRITE FA-R
           CLOSE FA
           OPEN INPUT SHARING WITH READ ONLY FA
           OPEN INPUT SHARING WITH ALL OTHER FB
           DISPLAY "L1 " SA " " SB
           CLOSE FB
           OPEN I-O SHARING WITH ALL OTHER FB
           DISPLAY "L2 " SA " " SB
           CLOSE FA
           OPEN INPUT SHARING WITH ALL OTHER FA
           OPEN INPUT SHARING WITH READ ONLY FB
           DISPLAY "L3 " SA " " SB
           CLOSE FA FB
           OPEN I-O SHARING WITH ALL OTHER FA
           OPEN INPUT SHARING WITH READ ONLY FB
           DISPLAY "L4 " SA " " SB
           CLOSE FA
           STOP RUN.
