      *>--- conformance-case
      *> id: pb7882_returning_items_not_index
      *> rules: [SR-13.18.60.3-10, 2014-SR-13.18.60.2-10,
      *>    2002-SR-13.16.58.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR10 (§2014:13.18.60.2 SR10, §2002:13.16.58.2
      *> SR9). The control of pb7882-program-returning-index,
      *> pb7882-call-returning-index and
      *> pb7882-function-returning-index: the RETURNING phrase of a
      *> CALL statement and of the procedure division header of a
      *> program and of a function names an integer item. The CALL
      *> statement is not executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7882M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P USAGE INDEX.
       01  W PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W NOT = 0
               CALL "PB7882X" RETURNING W
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM PB7882M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7882PR.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A USAGE INDEX.
       01  N PIC 9(4).
       PROCEDURE DIVISION RETURNING N.
       MAIN-PARA.
           GOBACK.
       END PROGRAM PB7882PR.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7882FR.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A USAGE INDEX.
       01  N PIC 9(4).
       PROCEDURE DIVISION RETURNING N.
       MAIN-PARA.
           GOBACK.
       END FUNCTION PB7882FR.
