      *>--- conformance-case
      *> id: local_file_of_a_contained_program_with_the_same_name
      *> rules: [GR-9.1.5-1, 2014-GR-9.1.5-1, 2002-GR-9.1.5-1,
      *>    GR-9.1.5-2, 2014-GR-9.1.5-2, 2002-GR-9.1.5-2,
      *>    2002-SR-14.8.47.2-20, 2014-SR-14.9.47.2-20,
      *>    SR-14.9.51.3-21]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:9.1.5 (the same in §2014:9.1.5 and §2002:9.1.5): what
      *> two runtime elements share is "An external file connector"
      *> (GR1), or a common file connector that they refer to by "an
      *> associated global file-name" (GR2). F of the outer program is
      *> neither external nor global, and the contained program
      *> describes an F of its own, on another physical file. So the
      *> two have two connectors: the inner OPEN succeeds while the
      *> outer F is open (00, not 41), the inner CLOSE leaves the outer
      *> F open (the next WRITE is 00, not 48), and each file has the
      *> records of its own program alone. Fails if connectors are kept
      *> by file-name for the run unit, or if a file-name of a
      *> contained program is sought in the containing program first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWNFOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ownfout.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT F
           DISPLAY "OUTER OPEN " ST
           MOVE "OUT1" TO R
           WRITE R
           DISPLAY "OUTER WRITE " ST
           CALL "OWNFIN"
           MOVE "OUT2" TO R
           WRITE R
           DISPLAY "OUTER WRITE " ST
           CLOSE F
           DISPLAY "OUTER CLOSE " ST
           OPEN INPUT F
           PERFORM 3 TIMES
               READ F
                   AT END DISPLAY "OUTER AT END"
                   NOT AT END DISPLAY "OUTER RECORD " R
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWNFIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ownfin.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT F
           DISPLAY "INNER OPEN " ST
           MOVE "INN1" TO R
           WRITE R
           DISPLAY "INNER WRITE " ST
           CLOSE F
           OPEN INPUT F
           PERFORM 2 TIMES
               READ F
                   AT END DISPLAY "INNER AT END"
                   NOT AT END DISPLAY "INNER RECORD " R
               END-READ
           END-PERFORM
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM OWNFIN.
       END PROGRAM OWNFOUT.
