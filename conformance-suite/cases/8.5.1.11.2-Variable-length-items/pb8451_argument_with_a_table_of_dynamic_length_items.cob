      *>--- conformance-case
      *> id: pb8451_argument_with_a_table_of_dynamic_length_items
      *> rules: [GR-8.5.1.11.2-p1, GR-14.9.25.4-9]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8451: a variable-length group whose
      *> dynamic-capacity table has elements that hold only
      *> dynamic-length items is an argument and a returned item.
      *>
      *> ISO 8.5.1.11.2: such an item "behaves in all respects as
      *> though it were in fact contiguous with its neighbors whenever
      *> a procedural operation is applied to a group containing it".
      *>
      *> 1  the formal parameter of a BY CONTENT argument: its items,
      *>    and DISPLAY of the group.
      *> 2  the argument is unchanged after the called program stored
      *>    in it.
      *> 3  the formal parameter of a BY REFERENCE argument.
      *> 4  a group MOVE to that parameter changes the argument
      *>    (14.9.25.4 GR9a).
      *> 5  a group MOVE to the RETURNING item of the called program.
      *>
      *> The argument is in turn a record of working-storage and an
      *> external one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8451B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 TYPEDEF GLOBAL.
          05 T OCCURS DYNAMIC CAPACITY IN C FROM 1.
             10 D PIC X DYNAMIC LENGTH.
          05 K PIC X.
       01 B TYPE S1.
       01 X EXTERNAL TYPE S1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ab" TO D OF B (1). MOVE "c" TO D OF B (2).
           MOVE "k" TO K OF B.
           CALL "PB8451C" AS NESTED USING BY CONTENT B.
           DISPLAY "2 " D OF B (1) "," D OF B (2) "," K OF B "," B.
           CALL "PB8451D" AS NESTED USING B.
           DISPLAY "4 " D OF B (1) "," D OF B (2) "," K OF B "," B.
           CALL "PB8451E" AS NESTED RETURNING B.
           DISPLAY "5 " D OF B (1) "," D OF B (2) "," K OF B "," B.
           MOVE "ab" TO D OF X (1). MOVE "c" TO D OF X (2).
           MOVE "k" TO K OF X.
           CALL "PB8451C" AS NESTED USING BY CONTENT X.
           DISPLAY "2 " D OF X (1) "," D OF X (2) "," K OF X "," X.
           CALL "PB8451D" AS NESTED USING X.
           DISPLAY "4 " D OF X (1) "," D OF X (2) "," K OF X "," X.
           CALL "PB8451E" AS NESTED RETURNING X.
           DISPLAY "5 " D OF X (1) "," D OF X (2) "," K OF X "," X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8451C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L TYPE S1.
       PROCEDURE DIVISION USING L.
       SUB-P.
           DISPLAY "1 " D OF L (1) "," D OF L (2) "," K OF L "," L.
           MOVE "z" TO D OF L (1).
           GOBACK.
       END PROGRAM PB8451C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8451D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A TYPE S1.
       LINKAGE SECTION.
       01 L TYPE S1.
       PROCEDURE DIVISION USING L.
       SUB-P.
           DISPLAY "3 " D OF L (1) "," D OF L (2) "," K OF L "," L.
           MOVE "q" TO D OF A (1). MOVE "r" TO D OF A (2).
           MOVE "s" TO K OF A. MOVE A TO L.
           GOBACK.
       END PROGRAM PB8451D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8451E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A TYPE S1.
       LINKAGE SECTION.
       01 L TYPE S1.
       PROCEDURE DIVISION RETURNING L.
       SUB-P.
           MOVE "tt" TO D OF A (1). MOVE "u" TO D OF A (2).
           MOVE "v" TO K OF A. MOVE A TO L.
           GOBACK.
       END PROGRAM PB8451E.
       END PROGRAM PB8451B.
