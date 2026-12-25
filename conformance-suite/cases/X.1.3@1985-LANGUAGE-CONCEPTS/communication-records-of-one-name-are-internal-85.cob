      *>--- conformance-case
      *> id: communication-records-of-one-name-are-internal-85
      *> rules: [1985-GR-X.1.3.4-p8]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.4 p8: "described in the Linkage, Communication, and
      *> Report Sections of a program are always considered to be
      *> internal to the program describing that data"
      *> TCDA and TCDB, compiled separately, describe the same cd-name
      *> CDO and the same data-names under it. TCDA stores the text
      *> length 11 and the destination ALPHA; TCDB, called then, stores
      *> 22 and OMEGA in its own. The items of TCDA are unchanged after
      *> the CALL. No message statement is executed.
      *> A compiler that keeps one record for the cd-name prints 22 and
      *> OMEGA for TCDA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TCDA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC Z(3)9.
       COMMUNICATION SECTION.
       CD  CDO FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       PROCEDURE DIVISION.
       P-1.
           MOVE 11 TO TL.
           MOVE "ALPHA" TO SD1.
           CALL "TCDB".
           MOVE TL TO E.
           DISPLAY "A " E " " SD1.
           STOP RUN.
       END PROGRAM TCDA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TCDB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC Z(3)9.
       COMMUNICATION SECTION.
       CD  CDO FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       PROCEDURE DIVISION.
       P-1.
           MOVE 22 TO TL.
           MOVE "OMEGA" TO SD1.
           MOVE TL TO E.
           DISPLAY "B " E " " SD1.
           EXIT PROGRAM.
       END PROGRAM TCDB.
