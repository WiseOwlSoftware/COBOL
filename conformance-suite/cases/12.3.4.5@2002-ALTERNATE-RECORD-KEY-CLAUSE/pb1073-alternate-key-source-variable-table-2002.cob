      *>--- conformance-case
      *> id: pb1073-alternate-key-source-variable-table-2002
      *> rules: [2002-SR-12.3.4.5.2-3]
      *> flag: {kind: syntax, at: [2002]}
      *> control: pb1073-alternate-key-source-variable-table-2002-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.5.2 SR3 - "Data-name-1 and data-name-2 shall not
      *> reference a variable-length data item": IG, an item of the
      *> SOURCE phrase, contains a table whose number of occurrences
      *> varies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AKODOB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "AKODOB.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
                 RECORD KEY IS IK
<<               ALTERNATE RECORD KEY IS PK SOURCE IS IA IG.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IXR.
           05  IK PIC X(3).
           05  IA PIC X(2).
           05  IG.
               10  IGN PIC 9.
               10  IGT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON IGN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF.
           CLOSE IXF.
           DISPLAY "DONE".
           STOP RUN.
