      *>--- conformance-case
      *> id: 2002-SR-14_8_29_2-2
      *> rules: [2002-SR-14.8.29.2-2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-14_8_29_2-2-legal
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.2 SR2: "The storage area associated with
      *> identifier-1 and the record area associated with file-name-1
      *> shall not be the same storage area."
      *> F1-REC is the only record of F1, and INTO names it. The
      *> control names an item of the working-storage section. Fails
      *> if the rule is applied to another record of the file only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. READREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN INPUT F1
<<         READ F1 INTO F1-REC
               AT END CONTINUE
           END-READ
           CLOSE F1
           STOP RUN.
