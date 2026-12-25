      *>--- conformance-case
      *> id: pb6888-rel-write-size-large-85
      *> rules: [1985-GR-VIII.4.9.4-8, 1985-GR-VIII.1.3.4-L2.5]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of pb1190_varying_advancing_bounds for a relative file. §1985:VIII.4.9.4 GR8: "The number of
      *> character positions in the record referenced by record-name-1 must not be larger than the largest or smaller than the
      *> smallest number of character positions allowed by the RECORD IS VARYING clause" ... "the execution of the WRITE statement is
      *> unsuccessful, the WRITE operation does not take place, the content of the record area ... is unaffected" (the status is a 4x
      *> one, §1985:VIII.1.3.4). VL = 5 is inside the 3 to 8 bounds, so the first WRITE succeeds (00). VL = 9 is larger than the largest, 8, so the second
      *> is unsuccessful with 44, the one critical status of the run, shown by the USE procedure of RV with the record area
      *> unchanged; the procedure ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6888WL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RV ASSIGN TO "pb6888ws.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RV
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON VL.
       01  VR PIC X(8).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  VL PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RV-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RV.
       RV-ERR-P.
           DISPLAY "USE FS=" FS " REC=" VR.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RV
           MOVE ALL "X" TO VR
           MOVE 5 TO VL
           WRITE VR
           DISPLAY "VL5=" FS
           MOVE ALL "X" TO VR
           MOVE 9 TO VL
           WRITE VR
           DISPLAY "NOT REACHED"
           STOP RUN.
