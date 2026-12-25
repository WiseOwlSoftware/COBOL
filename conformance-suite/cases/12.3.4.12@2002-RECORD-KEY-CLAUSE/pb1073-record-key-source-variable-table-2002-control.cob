      *>--- conformance-case
      *> id: pb1073-record-key-source-variable-table-2002-control
      *> rules: [2002-SR-12.3.4.12.2-3]
      *> accept: [2002]
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> The control of pb1073-record-key-source-variable-table-2002:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKODOBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "RKODOBK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
                 RECORD KEY IS PK SOURCE IS IK IA.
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
