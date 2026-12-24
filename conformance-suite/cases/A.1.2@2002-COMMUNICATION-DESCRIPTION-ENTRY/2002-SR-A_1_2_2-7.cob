      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-7
      *> rules: [2002-SR-A.1.2.2-7]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR7: "The optional clauses may be written in any
      *> order." The clauses of an output CD are written in another
      *> order than the general format has. The program is accepted,
      *> and the record described after the entry shows that the
      *> status, the error key and the destination still stand at their
      *> own positions of the area. A compiler that needs the order of
      *> the format, or that places the items in the order written,
      *> fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED-CNT PIC Z(3)9.
       COMMUNICATION SECTION.
       CD CD-OUT FOR OUTPUT
           SYMBOLIC DESTINATION IS OUT-DEST
           STATUS KEY IS OUT-STAT
           ERROR KEY IS OUT-ERR
           TEXT LENGTH IS OUT-LEN
           DESTINATION COUNT IS OUT-CNT.
       01 OUT-REC.
          02 FILLER PIC X(8).
          02 R-STAT PIC XX.
          02 R-ERR PIC X.
          02 R-DEST PIC X(12).
       PROCEDURE DIVISION.
           MOVE "AB" TO OUT-STAT
           MOVE "X" TO OUT-ERR
           MOVE "DESTINATION1" TO OUT-DEST
           MOVE 7 TO OUT-CNT
           MOVE OUT-CNT TO ED-CNT
           DISPLAY R-STAT
           DISPLAY R-ERR
           DISPLAY R-DEST
           DISPLAY ED-CNT
           STOP RUN.
