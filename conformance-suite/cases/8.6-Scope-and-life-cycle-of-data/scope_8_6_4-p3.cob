      *>--- conformance-case
      *> id: scope_8_6_4-p3
      *> rules: [GR-8.6.5-p2, GR-8.6.5-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.6.4 (Scope and life cycle of data). An output test:
      *> the DISPLAY lines of its .out are what the scope and
      *> persistence rules require of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDTX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "AAA".
       01 B PIC X(3) VALUE "BBB".
       01 X PIC X(3) BASED.
       PROCEDURE DIVISION.
           SET ADDRESS OF X TO ADDRESS OF A
           DISPLAY X
           SET ADDRESS OF X TO ADDRESS OF B
           DISPLAY X
           MOVE "ZZZ" TO X
           DISPLAY A
           DISPLAY B
           STOP RUN.
