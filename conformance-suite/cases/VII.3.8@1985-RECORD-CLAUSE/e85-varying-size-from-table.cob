      *>--- conformance-case
      *> id: e85-varying-size-from-table
      *> rules: [1985-GR-VII.3.8.4-10, 1985-GR-VII.3.8.4-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.8.4 GR10c: "If data-name-1 is not specified and
      *> the record does contain a variable occurrence data item", the
      *> size of the record written is "the sum of the fixed portion
      *> and that portion of the table described by the number of
      *> occurrences at the time of execution of the output statement".
      *> The records have 2 fixed characters and 2, then 3 entries of
      *> 2: 6 and 8 characters. The READ INTO moves the characters of
      *> the record alone (GR12b), here to a JUSTIFIED item, whose
      *> leading spaces show the size. The area holds 4 entries before
      *> each WRITE and the item of the DEPENDING ON phrase holds 4 at
      *> each READ: a compiler that writes the largest size, or takes
      *> the size from the item when it reads, shows 10 characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85K02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85K02.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F
               RECORD IS VARYING IN SIZE FROM 4 TO 10 CHARACTERS.
       01  F-R.
           05 F-H PIC X(2).
           05 F-T PIC X(2) OCCURS 1 TO 4 TIMES
               DEPENDING ON N.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  J PIC X(12) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE 4 TO N.
           MOVE "R1AABBCCDD" TO F-R.
           MOVE 2 TO N.
           WRITE F-R.
           MOVE 4 TO N.
           MOVE "R2EEFFGGHH" TO F-R.
           MOVE 3 TO N.
           WRITE F-R.
           CLOSE F.
           MOVE 4 TO N.
           OPEN INPUT F.
           PERFORM R1 2 TIMES.
           READ F AT END DISPLAY "END".
           CLOSE F.
           STOP RUN.
       R1.
           READ F INTO J AT END DISPLAY "EARLY END".
           DISPLAY "(" J ")".
