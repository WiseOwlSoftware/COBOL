      *>--- conformance-case
      *> id: write-relative-from-same-storage-85
      *> rules: [1985-SR-VIII.4.9.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: write-from-relative-refusal-control-85
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.9.3 SR1: "If identifier-1 is a
      *> function-identifier, it must reference an alphanumeric
      *> function. Record-name-1 and identifier-1 must not reference
      *> the same storage area." The marked statement breaks it: F-REC-2,
      *> the second record description entry of the file, has the
      *> storage area of F-REC under another name. A compiler that
      *> compares the names alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5W1B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C5W1BF.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC.
          05 F-K PIC X(10).
       01 F-REC-2 PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
<<         WRITE F-REC FROM F-REC-2
               INVALID KEY CONTINUE
           END-WRITE.
           CLOSE F.
           DISPLAY "OK".
           STOP RUN.
