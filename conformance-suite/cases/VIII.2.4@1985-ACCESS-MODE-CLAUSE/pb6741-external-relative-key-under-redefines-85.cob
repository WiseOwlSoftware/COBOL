      *>--- conformance-case
      *> id: pb6741-external-relative-key-under-redefines-85
      *> rules: [1985-GR-VIII.2.4.4-8]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB6741. REL-KEY is described under EXT-R, a level-01
      *> REDEFINES of the EXTERNAL record EXT-K. Its storage is the
      *> external record's, which is associated with the run unit
      *> (§1985:X.1.3.4), so it is an external data item and
      *> §1985:VIII.2.4.4 GR8's "must reference an external data item"
      *> holds of the RELATIVE KEY of the EXTERNAL file EXT-REL. The
      *> program is accepted; relative key 3 writes record 3 (status
      *> 00) and the key keeps its value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6741A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6741a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS REL-KEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX EXTERNAL.
       01  EXT-K IS EXTERNAL.
           05  FILLER PIC X(4).
       01  EXT-R REDEFINES EXT-K.
           05  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-REL.
           MOVE 3 TO REL-KEY.
           MOVE "THIRD" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "IK".
           DISPLAY "W " FS.
           CLOSE EXT-REL.
           IF REL-KEY = 3 DISPLAY "KEY=3".
           IF REL-KEY NOT = 3 DISPLAY "KEY CHANGED".
           STOP RUN.
