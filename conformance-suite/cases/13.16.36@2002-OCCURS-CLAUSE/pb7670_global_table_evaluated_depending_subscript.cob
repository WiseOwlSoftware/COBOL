      *>--- conformance-case
      *> id: pb7670_global_table_evaluated_depending_subscript
      *> rules: [2002-GR-13.16.36.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7670. The occurs-depending table of a GLOBAL record
      *> names its count by a table element whose subscript is an
      *> arithmetic expression with a division (§2002:8.4.1.2.1), and
      *> a contained program references the record. §2002:13.16.36.3
      *> GR7: "The value of the data item referenced by data-name-1
      *> represents the current number of occurrences." The subscript
      *> is evaluated at each reference (§2002:14.5.4), so the size of
      *> the record follows N, which the contained program changes.
      *>
      *> Derived. T holds the two counts (2 characters) and as many
      *> elements as CNT (N * 2 / 2) says: with N = 1, CNT (1) = 2 and
      *> the record is 4 characters; with N = 2, CNT (2) = 4 and it is 6.
      *> The elements 3 and 4 are stored again then, for their content
      *> was undefined while the count was 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7670T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9 VALUE 1 IS GLOBAL.
       01  T IS GLOBAL.
           05  CNT PIC 9 OCCURS 2 TIMES.
           05  E PIC X OCCURS 1 TO 4 TIMES
                   DEPENDING ON CNT (N * 2 / 2).
       PROCEDURE DIVISION.
           MOVE 2 TO CNT (1)
           MOVE 4 TO CNT (2)
           MOVE 2 TO N
           MOVE "A" TO E (1)
           MOVE "B" TO E (2)
           MOVE "C" TO E (3)
           MOVE "D" TO E (4)
           MOVE 1 TO N
           CALL "PB7670R"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7670R.
       PROCEDURE DIVISION.
           DISPLAY "[" T "]"
           MOVE 2 TO N
           MOVE "Y" TO E (3)
           MOVE "Z" TO E (4)
           DISPLAY "[" T "]"
           GOBACK.
       END PROGRAM PB7670R.
       END PROGRAM PB7670T.
