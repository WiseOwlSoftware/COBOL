      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-16-2
      *> rules: [2002-GR-14.8.33.3-16, 2014-GR-14.9.33.3-16,
      *>    GR-14.9.35.4-16]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.3 GR16 (§2014:14.9.33.3 GR16; §2023:14.9.35.4
      *> GR16, for a record sequential file): "If the number of bytes in the data
      *> item referenced by identifier-1, the runtime representation
      *> of literal-1, or the record referenced by record-name-1 is
      *> not equal to the number of bytes in the record being
      *> replaced, the execution of the REWRITE statement is
      *> unsuccessful and the I-O status in the rewrite file
      *> connector is set to '44'." Each record of the sequential
      *> file has 4 characters. REWRITE FILE FROM a literal and FROM
      *> an item, and a REWRITE of a record of another size, are
      *> tried with 3 and with 6 characters: 44 each time, and the
      *> USE procedure resumes after the statement. The same three
      *> with 4 characters replace their records. The file is then
      *> read back. Fails if an operand that is smaller is filled with
      *> spaces, or one that is larger is cut, and the status is 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSIZES.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwsizes.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS.
       01 F-3 PIC X(3).
       01 F-4 PIC X(4).
       01 F-6 PIC X(6).
       01 F-8 PIC X(8).
       01 F-2 PIC X(2).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       01 W-3 PIC X(3) VALUE "ITM".
       01 W-4 PIC X(4) VALUE "ITEM".
       01 W-6 PIC X(6) VALUE "ITEMS6".
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       E-1-P.
           DISPLAY "  USE " F-ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "REC1" TO F-4
           WRITE F-4
           MOVE "REC2" TO F-4
           WRITE F-4
           MOVE "REC3" TO F-4
           WRITE F-4
           CLOSE F
           OPEN I-O F
           DISPLAY "3 CHARACTERS"
           PERFORM GET-RECORD
           REWRITE FILE F FROM "LIT"
           DISPLAY "  LITERAL " F-ST
           PERFORM GET-RECORD
           REWRITE FILE F FROM W-3
           DISPLAY "  IDENTIFIER " F-ST
           PERFORM GET-RECORD
           MOVE "RCD" TO F-3
           REWRITE F-3
           DISPLAY "  RECORD " F-ST
           CLOSE F
           PERFORM SHOW-FILE
           OPEN I-O F
           DISPLAY "6 CHARACTERS"
           PERFORM GET-RECORD
           REWRITE FILE F FROM "LITLIT"
           DISPLAY "  LITERAL " F-ST
           PERFORM GET-RECORD
           REWRITE FILE F FROM W-6
           DISPLAY "  IDENTIFIER " F-ST
           PERFORM GET-RECORD
           MOVE "RCDRCD" TO F-6
           REWRITE F-6
           DISPLAY "  RECORD " F-ST
           CLOSE F
           PERFORM SHOW-FILE
           OPEN I-O F
           DISPLAY "4 CHARACTERS"
           PERFORM GET-RECORD
           REWRITE FILE F FROM "LITE"
           DISPLAY "  LITERAL " F-ST
           PERFORM GET-RECORD
           REWRITE FILE F FROM W-4
           DISPLAY "  IDENTIFIER " F-ST
           PERFORM GET-RECORD
           MOVE "RECD" TO F-4
           REWRITE F-4
           DISPLAY "  RECORD " F-ST
           CLOSE F
           PERFORM SHOW-FILE
           STOP RUN.
       GET-RECORD.
           READ F AT END DISPLAY "AT END" END-READ.
       SHOW-FILE.
           OPEN INPUT F
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
               READ F
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "  " F-4
               END-READ
           END-PERFORM
           CLOSE F.
