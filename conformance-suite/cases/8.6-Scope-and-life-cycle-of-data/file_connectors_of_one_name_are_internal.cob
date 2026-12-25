      *>--- conformance-case
      *> id: file_connectors_of_one_name_are_internal
      *> rules: [GR-8.6.3-p1, GR-8.6.3-p3, GR-8.6.3-p8,
      *>    2014-GR-8.6.2-p1, 2014-GR-8.6.2-p3, 2002-GR-8.6.2-p1,
      *>    2002-GR-8.6.2-p3, 2002-SR-8.6.2-p6, 2014-SR-8.6.2-p6,
      *>    SR-8.6.3-p6, 2002-GR-9.1.3-p3, 2014-GR-9.1.3-p3,
      *>    GR-9.1.3-p3, 2014-GR-13.18.22.3-2, 2002-GR-13.16.20.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.6.3, §2014:8.6.2, §2002:8.6.2: a file connector
      *> without the external attribute is internal, and its storage
      *> is associated only with the runtime module that describes
      *> it.
      *> Two programs describe a file F without the EXTERNAL clause,
      *> each on a physical file of its own. The first has its F open
      *> when it calls the second, which opens, writes and closes its
      *> F. Each status is 00, and the first program's F is still
      *> open: its second WRITE and its CLOSE have the status 00, and
      *> its file holds its own two records.
      *> Fails if both names reference one connector: the second OPEN
      *> gives 41, and the WRITE after the CALL gives 48.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCINT1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fcint1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F
           DISPLAY "1 OPEN " ST
           MOVE "ONE " TO FR
           WRITE FR
           CALL "FCINT2"
           MOVE "TWO " TO FR
           WRITE FR
           DISPLAY "1 WRITE " ST
           CLOSE F
           DISPLAY "1 CLOSE " ST
           OPEN INPUT F
           PERFORM 2 TIMES
              READ F AT END DISPLAY "1 END"
                 NOT AT END DISPLAY "1 READ " FR
              END-READ
           END-PERFORM
           READ F AT END DISPLAY "1 END"
              NOT AT END DISPLAY "1 READ " FR
           END-READ
           CLOSE F
           STOP RUN.
       END PROGRAM FCINT1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCINT2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fcint2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       P2.
           OPEN OUTPUT F
           DISPLAY "2 OPEN " ST
           MOVE "SUB " TO FR
           WRITE FR
           DISPLAY "2 WRITE " ST
           CLOSE F
           DISPLAY "2 CLOSE " ST
           GOBACK.
       END PROGRAM FCINT2.
