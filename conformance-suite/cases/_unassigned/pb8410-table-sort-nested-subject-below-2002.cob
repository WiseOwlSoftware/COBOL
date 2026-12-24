      *>--- conformance-case
      *> id: pb8410-table-sort-nested-subject-below-2002
      *> rules: []
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8410. §2002:14.8.36.2 SR13: "the rightmost subscript
      *> shall be the word ALL." The rule is COBOL-2002's alone, and
      *> COBOL-85 has no table SORT: SORT B (1) is refused there for the
      *> statement (COBOL0900), not for its subscripts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8410-BELOW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 A OCCURS 2.
             10 B OCCURS 3 PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "321654" TO T.
           SORT B (1) ASCENDING.
           DISPLAY T.
           STOP RUN.
