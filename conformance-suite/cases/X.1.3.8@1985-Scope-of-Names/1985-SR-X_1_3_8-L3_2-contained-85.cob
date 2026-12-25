      *>--- conformance-case
      *> id: 1985-SR-X_1_3_8-L3_2-contained-85
      *> rules: [1985-SR-X.1.3.8-L3.2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_1_3_8-L3_2-control-85
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.8: "The following types of user-defined words when
      *> they are declared in a Communication Section may be referenced
      *> only by statements and entries in that program which contains
      *> that section: 1. condition-name 2. data-name 3. record-name".
      *> The marked statement of the contained program references TL,
      *> which the Communication Section of the containing program
      *> declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCDCTL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHOWN PIC Z9.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 7 TO TL.
           CALL "PCDIN".
           MOVE TL TO SHOWN.
           DISPLAY "TL " SHOWN.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCDIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TX PIC 9.
       01  SHOWN PIC Z9.
       PROCEDURE DIVISION.
       SUB-PARA.
<<         MOVE 3 TO TL.
           MOVE TX TO SHOWN.
           DISPLAY "TX " SHOWN.
           EXIT PROGRAM.
       END PROGRAM PCDIN.
       END PROGRAM PCDCTL.
