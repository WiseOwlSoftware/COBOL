      *>--- conformance-case
      *> id: pb7522-same-as-varying-subscript-refused
      *> rules: [2002-SR-13.16.47.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - COBOL-2014 refuses any subscript on SAME AS
      *> data-name-1, "Data-name-1 shall not be subscripted.", and
      *> COBOL-2023 a data-name-1 subject to an OCCURS clause, so the
      *> data-name subscript COBOL-2002 admits
      *> (pb7522-same-as-varying-subscript-2002) is refused there.
      *>   cite.py: OK  §2014:13.18.49.2 SR1
      *>   cite.py: OK  §2023:13.18.49.3 SR1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522SR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 TIMES.
               10  X PIC 9(3).
       01  I PIC 9 VALUE 2.
       01  Y SAME AS X (I).
       PROCEDURE DIVISION.
           MOVE 12345 TO Y
           DISPLAY Y
           STOP RUN.
