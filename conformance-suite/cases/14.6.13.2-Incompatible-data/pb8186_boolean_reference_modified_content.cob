      *>--- conformance-case
      *> id: pb8186_boolean_reference_modified_content
      *> rules: [GR-14.6.13.2-1, 2014-GR-14.6.12.2-1, 2002-GR-14.5.12.2-1,
      *>    GR-8.4.3.3.4-6, 2014-GR-8.4.2.3.3-6, 2002-GR-8.4.2.3.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.12, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A reference-modified item "is considered to be an elementary data
      *> item" of its item's class and category, but a numeric or edited
      *> one is alphanumeric (2023:8.4.3.3.4 GR6, 2014 and 2002:8.4.2.3.3
      *> GR6). The part of a boolean item is a boolean item: where it is a
      *> sending item its content is checked (2023:14.6.13.2 GR1,
      *> 2014:14.6.12.2 GR1, 2002:14.5.12.2 GR1) and the positions outside
      *> it are not. The operand of a class condition is exempt, and so is
      *> a receiving one. B holds "1X01": B (2:2) is "X0", B (3:2) is "01".
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8186B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB8186F.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(2).
       WORKING-STORAGE SECTION.
       01 SEEN PIC X(10).
       01 B-AREA PIC X(4).
       01 B-GROUP REDEFINES B-AREA.
          05 B PIC 1(4) USAGE DISPLAY.
       01 N-AREA PIC X(4).
       01 N-GROUP REDEFINES N-AREA.
          05 N PIC 9(4).
       01 A2 PIC X(2).
       01 G2.
          05 G2B PIC 1(2) USAGE DISPLAY.
       01 R2 PIC 1(2) USAGE DISPLAY.
       01 K PIC 9(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       CHECK-SECTION SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       CHECK-PARAGRAPH.
           MOVE "RAISED" TO SEEN.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARAGRAPH.
           PERFORM SET-UP.
           MOVE B (2:2) TO R2.
           DISPLAY "MOVE TO BOOLEAN " SEEN.
           PERFORM SET-UP.
           MOVE B (3:2) TO R2.
           DISPLAY "MOVE TO BOOLEAN VALID PART " SEEN.
           PERFORM SET-UP.
           MOVE B (2:2) TO A2.
           DISPLAY "MOVE TO ALPHANUMERIC " SEEN.
           PERFORM SET-UP.
           MOVE B (2:2) TO G2.
           DISPLAY "MOVE TO GROUP " SEEN.
           PERFORM SET-UP.
           MOVE N (2:2) TO A2.
           DISPLAY "MOVE A NUMERIC PART " SEEN.
           PERFORM SET-UP.
           COMPUTE R2 = B (2:2).
           DISPLAY "COMPUTE " SEEN.
           PERFORM SET-UP.
           COMPUTE R2 = B (3:2).
           DISPLAY "COMPUTE VALID PART " SEEN.
           PERFORM SET-UP.
           IF B (2:2) = B"11" CONTINUE END-IF.
           DISPLAY "RELATION " SEEN.
           PERFORM SET-UP.
           IF B (3:2) = B"11" CONTINUE END-IF.
           DISPLAY "RELATION VALID PART " SEEN.
           PERFORM SET-UP.
           IF B (2:2) IS BOOLEAN CONTINUE END-IF.
           DISPLAY "CLASS CONDITION " SEEN.
           PERFORM SET-UP.
           EVALUATE B (2:2)
               WHEN B"11" CONTINUE
           END-EVALUATE.
           DISPLAY "EVALUATE SUBJECT " SEEN.
           PERFORM SET-UP.
           EVALUATE B"11"
               WHEN B (2:2) CONTINUE
           END-EVALUATE.
           DISPLAY "EVALUATE OBJECT " SEEN.
           PERFORM SET-UP.
           DISPLAY B (2:2).
           DISPLAY "DISPLAY " SEEN.
           PERFORM SET-UP.
           STRING B (2:2) DELIMITED BY SIZE INTO A2.
           DISPLAY "STRING " SEEN.
           PERFORM SET-UP.
           INITIALIZE R2 REPLACING BOOLEAN DATA BY B (2:2).
           DISPLAY "INITIALIZE " SEEN.
           PERFORM SET-UP.
           INSPECT B (2:2) TALLYING K FOR ALL B"1".
           DISPLAY "INSPECT TALLYING " SEEN.
           PERFORM SET-UP.
           INSPECT B (2:2) REPLACING ALL B"0" BY B"1".
           DISPLAY "INSPECT REPLACING " SEEN.
           PERFORM SET-UP.
           INSPECT R2 REPLACING ALL B (2:2) BY B"11".
           DISPLAY "INSPECT OPERAND " SEEN.
           PERFORM SET-UP.
           MOVE B"11" TO B (2:2).
           DISPLAY "RECEIVING " SEEN.
           PERFORM SET-UP.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (B (2:2)) TO K.
           DISPLAY "FUNCTION ARGUMENT " SEEN.
           OPEN OUTPUT F.
           PERFORM SET-UP.
           WRITE FR FROM B (2:2).
           DISPLAY "WRITE RECORD " SEEN.
           PERFORM SET-UP.
           WRITE FILE F FROM B (2:2).
           DISPLAY "WRITE FILE " SEEN.
           PERFORM SET-UP.
           WRITE FILE F FROM B (3:2).
           DISPLAY "WRITE FILE VALID PART " SEEN.
           CLOSE F.
           STOP RUN.
       SET-UP.
           MOVE "NOT RAISED" TO SEEN.
           MOVE "1X01" TO B-AREA.
           MOVE "1X01" TO N-AREA.
           MOVE B"11" TO R2.
           MOVE 0 TO K.
