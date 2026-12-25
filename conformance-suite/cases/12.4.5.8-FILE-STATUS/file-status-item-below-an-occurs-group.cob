      *>--- conformance-case
      *> id: file-status-item-below-an-occurs-group
      *> rules: [SR-12.4.5.8.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: g2023-file-status-occurs-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.8.3 SR1 - "Data-name-1 shall not be subject to
      *> any OCCURS clauses": the clause is in the entry of the group
      *> WS-ROW, above WS-FS. g2023-file-status-occurs has it in the
      *> entry of the item itself. Fails if a compiler looks for the
      *> clause in the entry of data-name-1 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSBOCG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "FSBOCG.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-R2
<<             FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RLF.
       01  RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-RKT.
           05  WS-ROW OCCURS 3 TIMES.
               10  WS-FS PIC XX.
       01  WS-R2 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
