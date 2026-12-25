      *>--- conformance-case
      *> id: pb7882-function-returning-index
      *> rules: [SR-13.18.60.3-10, 2014-SR-13.18.60.2-10,
      *>    2002-SR-13.16.58.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7882_returning_items_not_index
      *> source-format: fixed
      *>---
      *> kb/Work PB7882. §2023:13.18.60.3 SR10 (§2014:13.18.60.2 SR10,
      *> §2002:13.16.58.2 SR9): "An index data item may be referenced
      *> explicitly only in" a list of places that has the USING phrase
      *> of a procedure division header and of a CALL statement, and
      *> not their RETURNING phrase. The marked line is the header of
      *> the function PB7882FR.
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
<<     PROCEDURE DIVISION RETURNING A.
       MAIN-PARA.
           GOBACK.
       END FUNCTION PB7882FR.
