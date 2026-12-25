      *>--- conformance-case
      *> id: 2002-SR-14_8_32_2-1
      *> rules: [2002-SR-14.8.32.2-1]
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-14_8_32_2-1-legal
      *> source-format: fixed
      *>---
      *> §2002:14.8.32.2 SR1: "The storage area associated with
      *> identifier-1 and the record area associated with file-name-1
      *> shall not be the same storage area."
      *> SORT-REC is the only record of SORT-FILE, and INTO names it.
      *> The control names an item of the working-storage section.
      *> Fails if the rule is applied to another record of the file
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(5).
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-REC
               INPUT PROCEDURE IS IN-PARA
               OUTPUT PROCEDURE IS OUT-PARA.
           STOP RUN.
       IN-PARA.
           MOVE "HELLO" TO SORT-REC.
           RELEASE SORT-REC.
       OUT-PARA.
<<         RETURN SORT-FILE INTO SORT-REC
               AT END MOVE "Y" TO WS-EOF
           END-RETURN.
