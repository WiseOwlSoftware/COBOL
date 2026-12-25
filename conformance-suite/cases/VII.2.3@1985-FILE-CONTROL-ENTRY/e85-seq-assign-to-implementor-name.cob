      *>--- conformance-case
      *> id: e85-seq-assign-to-implementor-name
      *> rules: [1985-GR-VII.2.3.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.3.4 GR3: "The ASSIGN clause specifies the
      *> association of the file referenced by file-name-1 to a storage
      *> medium referenced by implementor-name-1 or literal-1."
      *> OUT-FILE and IN-FILE are assigned to one implementor-name,
      *> S7DASQD, so they are associated with one storage medium: the
      *> records written through OUT-FILE are read through IN-FILE. (The
      *> sequential and the relative file with literal-1 are shown in
      *> other tests.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DASQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO S7DASQD
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO S7DASQD
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(5).
       FD  IN-FILE.
       01  IN-REC PIC X(5).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT OUT-FILE.
           MOVE "ALPHA" TO OUT-REC.
           WRITE OUT-REC.
           MOVE "BRAVO" TO OUT-REC.
           WRITE OUT-REC.
           CLOSE OUT-FILE.
           OPEN INPUT IN-FILE.
       P2.
           READ IN-FILE AT END GO TO P3.
           DISPLAY IN-REC.
           GO TO P2.
       P3.
           CLOSE IN-FILE.
           STOP RUN.
