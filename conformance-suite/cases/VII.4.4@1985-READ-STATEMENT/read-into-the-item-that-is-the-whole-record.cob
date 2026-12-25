      *>--- conformance-case
      *> id: read-into-the-item-that-is-the-whole-record
      *> rules: [2002-SR-14.8.29.2-2, 1985-SR-VII.4.4.3-1]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: record-item-as-from-or-into-operand-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.2 SR2: "The storage area associated with
      *> identifier-1 and the record area associated with file-name-1
      *> shall not be the same storage area." §1985:VII.4.4.3 SR1 has
      *> the same sentence with "must". F-ITEM is the only item of the
      *> one record of F, so it has the storage of the record area. A
      *> compiler that compares only the records of the file (level 01)
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609RII.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m609rii.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05  F-ITEM PIC X(4).
       WORKING-STORAGE SECTION.
       01  W1 PIC X(4) VALUE "WORK".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           WRITE F-REC FROM W1.
           CLOSE F.
           MOVE "GONE" TO W1.
           OPEN INPUT F.
<<         READ F INTO F-ITEM AT END DISPLAY "NO RECORD".
           DISPLAY W1.
           CLOSE F.
           STOP RUN.
