      *>--- conformance-case
      *> id: e85-rel-assign-to-implementor-name
      *> rules: [1985-GR-VIII.2.3.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.3.4 GR4: "The ASSIGN clause specifies the
      *> association of the file referenced by file-name-1 to a storage
      *> medium referenced by implementor-name-1 or literal-1."
      *> OUT-FILE and IN-FILE are assigned to one implementor-name,
      *> S7DARLD, so they are associated with one storage medium: the
      *> records written through OUT-FILE are read through IN-FILE. (The
      *> sequential and the relative file with literal-1 are shown in
      *> other tests.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DARL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO S7DARLD
               ORGANIZATION IS RELATIVE.
           SELECT IN-FILE ASSIGN TO S7DARLD
               ORGANIZATION IS RELATIVE.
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
           WRITE OUT-REC INVALID KEY DISPLAY "INVALID".
           MOVE "BRAVO" TO OUT-REC.
           WRITE OUT-REC INVALID KEY DISPLAY "INVALID".
           CLOSE OUT-FILE.
           OPEN INPUT IN-FILE.
       P2.
           READ IN-FILE AT END GO TO P3.
           DISPLAY IN-REC.
           GO TO P2.
       P3.
           CLOSE IN-FILE.
           STOP RUN.
