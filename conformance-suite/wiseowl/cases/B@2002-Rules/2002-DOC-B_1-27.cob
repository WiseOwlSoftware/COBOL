      *>--- conformance-case
      *> id: 2002-DOC-B_1-27
      *> rules: [2002-DOC-B.1-27]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2002 B.1 item 27: the 9x communication status
      *> keys are the implementor's; 91 is "the MCS definition file
      *> cannot be used" (docs/conformance 2002-DOC-B.1-27). The
      *> program writes a definition file that is not JSON, then SENDs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2B127.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 1 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
           OPEN OUTPUT MCS-DEFS
           MOVE "{{{ not json" TO DEFS-REC
           WRITE DEFS-REC
           CLOSE MCS-DEFS
           MOVE 1 TO OUT-CNT
           MOVE "D1" TO OUT-DEST (1)
           MOVE 5 TO OUT-LEN
           MOVE "XX" TO OUT-STAT
           SEND COUT FROM MSG WITH EMI
           DISPLAY "SEND " OUT-STAT
           STOP RUN.
