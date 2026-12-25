      *>--- conformance-case
      *> id: pb1190_varying_advancing_bounds-min-use-85
      *> rules: [1985-GR-VII.4.7.4-8, 1985-GR-VII.3.8.4-4,
      *>     1985-GR-VII.3.8.4-10, 1985-GR-VII.1.3.5-4,
      *>     1985-GR-VII.1.3.5-L2.4]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.7.4 GR8: "the execution of the WRITE statement
      *> is unsuccessful, the WRITE operation does not take place"
      *> A record whose length is smaller than the smallest (3)
      *> allowed by RECORD IS VARYING 3 TO 8 is refused 44 by a
      *> WRITE, with or without an ADVANCING phrase; a record of 5 is
      *> written (00).
      *> Sibling of the withdrawn pb1190_varying_advancing_bounds
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1190VI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "pb1190umin.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD VF RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
             DEPENDING ON VL.
       01 VR PIC X(8).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 VL PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON VF.
       D1-P.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT VF
           MOVE ALL "X" TO VR
           MOVE 5 TO VL
           WRITE VR
           DISPLAY "PLAIN-VL5=" FS
           MOVE 2 TO VL
           WRITE VR BEFORE ADVANCING 1 LINE
           DISPLAY "UNREACHED"
           STOP RUN.
