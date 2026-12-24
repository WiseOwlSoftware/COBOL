      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-13
      *> rules: [2002-SR-A.1.2.2-13]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR13: "There is no restriction on the value of
      *> the data item referenced by data-name-1." Data-name-1 is the
      *> item of the DESTINATION COUNT clause. The table has 2
      *> destinations, and the item is given 9999: the program is
      *> accepted and the item keeps the value. A compiler or a run
      *> time that refuses or changes a value outside 1 to 2 prints
      *> another line. No SEND is executed with the value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EDIT PIC Z(3)9.
       COMMUNICATION SECTION.
       CD CD-OUT FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 9999 TO OUT-COUNT
           MOVE OUT-COUNT TO WS-EDIT
           DISPLAY "[" WS-EDIT "]"
           STOP RUN.
