*>--- conformance-case
*> id: pb881-move-corresponding-constant-record-ok
*> rules: [SR-13.18.15.3-2, 2014-SR-13.18.15.2-2]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> The control of pb881-move-corresponding-constant-record: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C204F6EDE4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S.
          05 F1 PIC X(3) VALUE "new".
       01 CG CONSTANT RECORD.
          05 F1 PIC X(3) VALUE "old".
       PROCEDURE DIVISION.
       MAIN.
           MOVE CORRESPONDING CG TO S
           STOP RUN.
