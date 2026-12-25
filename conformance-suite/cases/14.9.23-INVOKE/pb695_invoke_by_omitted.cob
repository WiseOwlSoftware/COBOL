*>--- conformance-case
*> id: pb695_invoke_by_omitted
*> rules: [2002-FMT-14.8.22.1, 2014-FMT-14.9.22.1, FMT-14.9.23.2]
*> accept: {from: 2002}
*> requires: [A.3-15]
*> source-format: free
*>---
*> §2002:14.8.22.1, §2014:14.9.22.1, §2023:14.9.23.2: BY is an optional word in each of the
*> phrases [BY REFERENCE], [BY CONTENT] and [BY VALUE] of an argument, so it may be left out
*> and the phrase keeps its meaning.
*> ARG: the method gets the three arguments: 11, 22 and 7.
*> REF: A, passed by reference, is the item that the method changes: AA.
*> CON, VAL: B, passed by content, and N, passed by value, keep their contents, 22 and 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB695INVBY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB695INVD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB695INVD.
       01 A PIC X(2) VALUE "11".
       01 B PIC X(2) VALUE "22".
       01 N PIC S9(4) BINARY VALUE 7.
       01 N-E PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB695INVD "NEW" RETURNING O
           INVOKE O "MIX" USING REFERENCE A CONTENT B VALUE N
           DISPLAY "REF=" A
           DISPLAY "CON=" B
           MOVE N TO N-E
           DISPLAY "VAL=" N-E
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM PB695INVBY.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB695INVB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.

       METHOD-ID. MIX.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 V-E PIC Z(3)9.
       LINKAGE SECTION.
       01 LREF PIC X(2).
       01 LCON PIC X(2).
       01 LVAL PIC S9(4) BINARY.
       PROCEDURE DIVISION USING LREF LCON BY VALUE LVAL.
       M.
           MOVE LVAL TO V-E
           DISPLAY "ARG=" LREF LCON V-E
           MOVE "AA" TO LREF
           MOVE "BB" TO LCON
           MOVE 9 TO LVAL
           GOBACK.
       END METHOD MIX.

       END OBJECT.
       END CLASS PB695INVB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB695INVD INHERITS PB695INVB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB695INVB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB695INVD.
