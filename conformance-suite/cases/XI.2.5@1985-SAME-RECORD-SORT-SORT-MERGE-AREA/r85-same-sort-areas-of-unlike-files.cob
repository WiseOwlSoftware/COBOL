      *>--- conformance-case
      *> id: r85-same-sort-areas-of-unlike-files
      *> rules: [1985-SR-XI.2.5.3-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.3 SR6: "The files referenced in the SAME
      *> RECORD/SORT/SORT-MERGE AREA clause need not all have the same
      *> organization or access."
      *> Each clause names a sort-merge file, a sequential file and a
      *> relative file with another access mode: random in the SAME SORT
      *> AREA clause, dynamic in the SAME SORT-MERGE AREA clause. Each
      *> file holds the record written to it after the sort of its
      *> clause. Fails if a clause is refused, or if a sort disturbs a
      *> closed file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ESAU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "R7ESAUA".
           SELECT S2 ASSIGN TO "R7ESAUB".
           SELECT SEQ-A ASSIGN TO "R7ESAUC"
               ORGANIZATION IS SEQUENTIAL.
           SELECT REL-A ASSIGN TO "R7ESAUD"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK-A.
           SELECT SEQ-B ASSIGN TO "R7ESAUE"
               ORGANIZATION IS SEQUENTIAL.
           SELECT REL-B ASSIGN TO "R7ESAUF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK-B.
       I-O-CONTROL.
           SAME SORT AREA FOR S1 SEQ-A REL-A
           SAME SORT-MERGE AREA FOR S2 SEQ-B REL-B.
       DATA DIVISION.
       FILE SECTION.
       SD  S1.
       01  S1-REC.
           05  S1-K PIC X(3).
       SD  S2.
       01  S2-REC.
           05  S2-K PIC X(3).
       FD  SEQ-A.
       01  SEQ-A-REC PIC X(5).
       FD  REL-A.
       01  REL-A-REC PIC X(5).
       FD  SEQ-B.
       01  SEQ-B-REC PIC X(5).
       FD  REL-B.
       01  REL-B-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  RK-A PIC 9 VALUE 2.
       01  RK-B PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       P1.
           OPEN OUTPUT SEQ-A REL-A SEQ-B REL-B.
           MOVE "SEQ-A" TO SEQ-A-REC.
           WRITE SEQ-A-REC.
           MOVE "REL-A" TO REL-A-REC.
           WRITE REL-A-REC INVALID KEY DISPLAY "INVALID A".
           MOVE "SEQ-B" TO SEQ-B-REC.
           WRITE SEQ-B-REC.
           MOVE "REL-B" TO REL-B-REC.
           WRITE REL-B-REC INVALID KEY DISPLAY "INVALID B".
           CLOSE SEQ-A REL-A SEQ-B REL-B.
           SORT S1 ON ASCENDING KEY S1-K
               INPUT PROCEDURE IS IN-1 OUTPUT PROCEDURE IS OUT-1.
           SORT S2 ON DESCENDING KEY S2-K
               INPUT PROCEDURE IS IN-2 OUTPUT PROCEDURE IS OUT-2.
           OPEN INPUT SEQ-A REL-A SEQ-B REL-B.
           READ SEQ-A AT END DISPLAY "NO RECORD".
           READ REL-A INVALID KEY DISPLAY "NO RECORD".
           READ SEQ-B AT END DISPLAY "NO RECORD".
           READ REL-B INVALID KEY DISPLAY "NO RECORD".
           DISPLAY SEQ-A-REC " " REL-A-REC.
           DISPLAY SEQ-B-REC " " REL-B-REC.
           CLOSE SEQ-A REL-A SEQ-B REL-B.
           STOP RUN.
       IN-1 SECTION.
       P1.
           MOVE "BBB" TO S1-K.
           RELEASE S1-REC.
           MOVE "AAA" TO S1-K.
           RELEASE S1-REC.
       OUT-1 SECTION.
       P1.
           RETURN S1 AT END GO TO P2.
           DISPLAY "SORT AREA " S1-K.
           GO TO P1.
       P2.
           EXIT.
       IN-2 SECTION.
       P1.
           MOVE "CCC" TO S2-K.
           RELEASE S2-REC.
           MOVE "DDD" TO S2-K.
           RELEASE S2-REC.
       OUT-2 SECTION.
       P1.
           RETURN S2 AT END GO TO P2.
           DISPLAY "SORT-MERGE AREA " S2-K.
           GO TO P1.
       P2.
           EXIT.
