      *>--- conformance-case
      *> id: 2014-FMT-14_9_35_1
      *> rules: [2014-FMT-14.9.35.1]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.1, the SET statement: in format 7 the word OF of
      *> ADDRESS OF data-name-1 is optional and is left out for B1, and
      *> in format 10 more than one pointer is named before UP BY and
      *> DOWN BY.
      *> P1 and P2 hold the address of T, "abcd". Two bytes up is c, and
      *> one down from there b, for each of the two pointers. Fails if a
      *> form is refused or if only the first pointer moves.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF088.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(4) VALUE "abcd".
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 B1 PIC X BASED.
       01 B2 PIC X BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P1 P2 TO ADDRESS OF T
           SET P1 P2 UP BY 2
           SET ADDRESS B1 TO P1
           SET ADDRESS OF B2 TO P2
           DISPLAY B1 B2
           SET P1 P2 DOWN BY 1
           SET ADDRESS OF B1 TO P1
           SET ADDRESS OF B2 TO P2
           DISPLAY B1 B2
           STOP RUN.
