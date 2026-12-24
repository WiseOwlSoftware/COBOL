      *>--- conformance-case
      *> id: pb7899_dynamic_value_passed_by_reference
      *> rules: [GR-14.6.2.3.2-L2.2, GR-14.2.3-8, GR-13.18.49.4-1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7899.
      *> §2023:14.6.2.3.2: data in the initial state "is initialized as
      *> described in 13.18.63, VALUE clause"; only a dynamic-length
      *> item "specified without a VALUE clause" starts with length
      *> zero.
      *> DERIVATION: each item with a VALUE clause starts with it,
      *> whether or not a CALL passes it BY REFERENCE; Z has none and
      *> starts with length zero.
      *> - SUB1 sees the initial values (§2023:14.2.3 GR8). C is SAME
      *>  AS A, so it has the DYNAMIC LENGTH clause of A.
      *> - SUB2 changes X and L. X keeps the change until the CANCEL; L
      *>  is in its initial state at each activation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7899A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X DYNAMIC LENGTH LIMIT 9 VALUE "abc".
       01 N PIC N DYNAMIC LENGTH LIMIT 9 VALUE N"xy".
       01 Z PIC X DYNAMIC LENGTH LIMIT 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" X "][" N "][" Z "]"
           CALL "SUB1" USING X N Z
           CALL "SUB1" USING Z N X
           DISPLAY "[" X "][" N "][" Z "]"
           CALL "SUB2"
           CALL "SUB2"
           CANCEL "SUB2"
           CALL "SUB2"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1 IS COMMON.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X DYNAMIC LENGTH LIMIT 9.
       01 B PIC N DYNAMIC LENGTH LIMIT 9.
       01 C SAME AS A.
       PROCEDURE DIVISION USING A B C.
       SUB-PARA.
           DISPLAY "SUB1 [" A "][" B "][" C "]"
           MOVE "new" TO C
           GOBACK.
       END PROGRAM SUB1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X DYNAMIC LENGTH LIMIT 9 VALUE "work".
       01 N PIC N DYNAMIC LENGTH LIMIT 9 VALUE N"n".
       LOCAL-STORAGE SECTION.
       01 L PIC X DYNAMIC LENGTH LIMIT 9 VALUE "local".
       PROCEDURE DIVISION.
       SUB-PARA.
           CALL "SUB1" USING X N L
           MOVE "kept" TO X
           GOBACK.
       END PROGRAM SUB2.
       END PROGRAM PB7899A.
