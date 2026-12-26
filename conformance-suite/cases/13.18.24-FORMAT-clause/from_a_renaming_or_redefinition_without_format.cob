      *>--- conformance-case
      *> id: from_a_renaming_or_redefinition_without_format
      *> rules: [SR-13.18.24.3-2, 2014-SR-13.18.24.2-2,
      *>    2002-SR-13.16.22.2-2]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.3 SR2 (§2014:13.18.24.2 SR2, §2002:13.16.22.2
      *> SR2): the REDEFINES and RENAMES clauses shall not be specified
      *> "in a record description entry associated with a file
      *> description entry in which a FORMAT clause is specified or in
      *> the data description entry of the identifier specified in a
      *> FROM phrase in a REWRITE or WRITE statement referencing that
      *> file description entry". The entry of F has no FORMAT clause,
      *> so its record description has a REDEFINES and a RENAMES entry,
      *> and both statements take an identifier of either kind.
      *> Fails if such an identifier is refused for every file. The
      *> refusals are c13r-format-redefines-in-write-from-flagged and
      *> its three neighbours.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3FRM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P7S3FRM.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05  F-A PIC X(4).
           05  F-B REDEFINES F-A PIC X(4).
       66  F-C RENAMES F-B.
       WORKING-STORAGE SECTION.
       01  W1.
           05  W1-A PIC X(2) VALUE "AB".
           05  W1-B PIC X(2) VALUE "CD".
       66  W1-ALL RENAMES W1-A THRU W1-B.
       01  W2 PIC X(4) VALUE "EFGH".
       01  W2-AGAIN REDEFINES W2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           WRITE F-REC FROM W1-ALL
           WRITE F-REC FROM W2-AGAIN
           CLOSE F
           PERFORM SHOW-P
           MOVE "IJ" TO W1-A
           MOVE "KLMN" TO W2
           OPEN I-O F
           READ F AT END DISPLAY "AT END" END-READ
           REWRITE F-REC FROM W2-AGAIN
           READ F AT END DISPLAY "AT END" END-READ
           REWRITE F-REC FROM W1-ALL
           CLOSE F
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           OPEN INPUT F
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY F-A " " F-B " " F-C
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY F-A " " F-B " " F-C
           CLOSE F.
