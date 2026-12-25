      *>--- conformance-case
      *> id: occurs-depending-count-before-rewrite-and-release
      *> rules: [2002-GR-13.16.36.3-9, 2014-GR-13.18.38.3-9,
      *>    GR-13.18.38.4-9]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2002:13.16.36.3 GR9 (§2014:13.18.38.3 GR9, §2023:13.18.38.4
      *> GR9): with the VARYING phrase of the RECORD clause, and without
      *> its DEPENDING phrase, "the content of the data item referenced
      *> by data-name-1 of the OCCURS clause shall be set to the number
      *> of occurrences to be written before the execution of any
      *> RELEASE, REWRITE, or WRITE statement referencing that record
      *> description entry."
      *> A record of the indexed file X is the key, the count and the
      *> occurrences. It is written with 2 occurrences, 4 characters,
      *> and rewritten with a count of 5, 7 characters. Y names the same
      *> file with DEPENDING ON W-L, so a READ gives the number of
      *> characters of the record: 4 for the record that stays as
      *> written, 7 for the other one.
      *> The sort file S has the VARYING phrase too. Two records are
      *> released, with 4 and with 1 occurrences, and the file G that
      *> the SORT gives is read in the same way: 2 and 5 characters.
      *> A compiler that keeps the size of the first WRITE, or writes
      *> the maximum of 8 or 7 characters, displays other numbers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDREWR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "ocdrewr1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-K.
           SELECT Y ASSIGN TO "ocdrewr1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS Y-K.
           SELECT S ASSIGN TO "ocdrewrs.tmp".
           SELECT G ASSIGN TO "ocdrewr2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT H ASSIGN TO "ocdrewr2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  X RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS.
       01  X-REC.
           05  X-K PIC X.
           05  X-N PIC 9.
           05  X-T PIC X OCCURS 1 TO 6 TIMES DEPENDING ON X-N.
       FD  Y RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
           DEPENDING ON W-L.
       01  Y-REC.
           05  Y-K PIC X.
           05  Y-R PIC X(7).
       SD  S RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS.
       01  S-REC.
           05  S-N PIC 9.
           05  S-T PIC X OCCURS 1 TO 6 TIMES DEPENDING ON S-N.
       FD  G RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS.
       01  G-REC PIC X(7).
       01  G-MIN PIC X(2).
       FD  H RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS
           DEPENDING ON W-L.
       01  H-REC PIC X(7).
       WORKING-STORAGE SECTION.
       01  W-L PIC 99.
       01  W-E PIC Z9.
       01  W-END PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT X
           MOVE 2 TO X-N
           MOVE "A" TO X-K
           MOVE "a" TO X-T (1) X-T (2)
           WRITE X-REC INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE 2 TO X-N
           MOVE "B" TO X-K
           MOVE "b" TO X-T (1) X-T (2)
           WRITE X-REC INVALID KEY DISPLAY "INVALID" END-WRITE
           CLOSE X
           OPEN I-O X
           MOVE 5 TO X-N
           MOVE "B" TO X-K
           MOVE "c" TO X-T (1) X-T (2) X-T (3) X-T (4) X-T (5)
           REWRITE X-REC INVALID KEY DISPLAY "INVALID" END-REWRITE
           CLOSE X
           OPEN INPUT Y
           MOVE "N" TO W-END
           PERFORM UNTIL W-END = "Y"
               READ Y
                   AT END MOVE "Y" TO W-END
                   NOT AT END
                       MOVE W-L TO W-E
                       DISPLAY "X" W-E " [" Y-REC (1:W-L) "]"
               END-READ
           END-PERFORM
           CLOSE Y
           SORT S ON ASCENDING KEY S-N
               INPUT PROCEDURE IS IN-P
               GIVING G
           OPEN INPUT H
           MOVE "N" TO W-END
           PERFORM UNTIL W-END = "Y"
               READ H
                   AT END MOVE "Y" TO W-END
                   NOT AT END
                       MOVE W-L TO W-E
                       DISPLAY "S" W-E " [" H-REC (1:W-L) "]"
               END-READ
           END-PERFORM
           CLOSE H
           STOP RUN.
       IN-P.
           MOVE 4 TO S-N
           MOVE "d" TO S-T (1) S-T (2) S-T (3) S-T (4)
           RELEASE S-REC
           MOVE 1 TO S-N
           MOVE "e" TO S-T (1)
           RELEASE S-REC.
