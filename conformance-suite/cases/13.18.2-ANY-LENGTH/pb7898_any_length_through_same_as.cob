      *>--- conformance-case
      *> id: pb7898_any_length_through_same_as
      *> rules: [GR-13.18.2.4-1, 2002-GR-13.16.2.3-1,
      *>    GR-13.18.49.4-1, 2002-GR-13.16.47.3-1,
      *>    2014-GR-13.18.49.3-1, GR-14.2.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7898.
      *> §2023:13.18.49.4 GR1: the SAME AS clause acts "as though the
      *> data description identified by data-name-1 had been coded in
      *> place" of it, and its list of excluded clauses does not name
      *> ANY LENGTH. So B is an ANY LENGTH item, and its length "is the
      *> length of the corresponding argument" (§2023:13.18.2.4 GR1 b).
      *> DERIVATION: A has the 3 characters of its argument and B the 5
      *> of its own. "zyxwvut" fills the 5 of B; B (4:2) is "wv", left
      *> in the 3 of A. The RETURNING item has the length 6 of the
      *> activator's receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7898A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7898C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "abc".
       01 Y PIC X(5) VALUE "defgh".
       01 R PIC X(6) VALUE SPACES.
       01 O USAGE OBJECT REFERENCE PB7898C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUB1" USING X Y RETURNING R
           DISPLAY "[" X "][" Y "][" R "]"
           MOVE "abc" TO X
           MOVE "defgh" TO Y
           INVOKE PB7898C "NEW" RETURNING O
           INVOKE O "SHOW" USING X Y RETURNING R
           DISPLAY "[" X "][" Y "][" R "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 A PIC X ANY LENGTH.
       01 B SAME AS A.
       01 C SAME AS B.
       PROCEDURE DIVISION USING A B RETURNING C.
       SUB-PARA.
           MOVE FUNCTION LENGTH(B) TO N
           DISPLAY "[" A "][" B "] " N
           MOVE "zyxwvut" TO B
           MOVE B(4:2) TO A
           MOVE "RETURNED" TO C
           GOBACK.
       END PROGRAM SUB1.
       END PROGRAM PB7898A.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7898C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 A PIC X ANY LENGTH.
       01 B SAME AS A.
       01 C SAME AS B.
       PROCEDURE DIVISION USING A B RETURNING C.
       SHOW-PARA.
           MOVE FUNCTION LENGTH(B) TO N
           DISPLAY "[" A "][" B "] " N
           MOVE "zyxwvut" TO B
           MOVE B(4:2) TO A
           MOVE "RETURNED" TO C.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB7898C.
