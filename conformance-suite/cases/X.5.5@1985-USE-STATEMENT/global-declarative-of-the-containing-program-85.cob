      *>--- conformance-case
      *> id: global-declarative-of-the-containing-program-85
      *> rules: [1985-GR-X.5.5.4-1, 1985-GR-X.5.6.4-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.5.5.4 GR1b and §1985:X.5.6.4 GR1b: "The declarative in
      *> which the GLOBAL phrase is specified and which is within the
      *> program directly containing the program which was last
      *> examined for a qualifying declarative." GDCA contains GDCB and
      *> GDCC, which is COMMON. GDCA and GDCB each have a GLOBAL
      *> declarative for the detail DTL and for the file GF. GDCB
      *> presents DTL itself, so its own declarative runs. Then GDCB
      *> calls GDCC, which has none: its GENERATE and its second READ
      *> (the end of the file) select the declaratives of GDCA, which
      *> contains it, not those of GDCB, which called it. A compiler
      *> that searches outward along the calling programs shows OF B in
      *> place of OF A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GDCA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "GDCA.RPT".
           SELECT GF ASSIGN TO "GDCA.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF GLOBAL REPORT IS R.
       FD  GF GLOBAL.
       01  GF-REC PIC X(4).
       REPORT SECTION.
       RD  R GLOBAL.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       UR SECTION.
           USE GLOBAL BEFORE REPORTING DTL.
       UR-P.
           DISPLAY "REPORTING OF A".
       UE SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON GF.
       UE-P.
           DISPLAY "ERROR OF A".
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT GF.
           MOVE "ONE." TO GF-REC.
           WRITE GF-REC.
           CLOSE GF.
           OPEN INPUT GF.
           OPEN OUTPUT RPTF.
           INITIATE R.
           CALL "GDCB".
           TERMINATE R.
           CLOSE RPTF GF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GDCB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UR SECTION.
           USE GLOBAL BEFORE REPORTING DTL.
       UR-P.
           DISPLAY "REPORTING OF B".
       UE SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON GF.
       UE-P.
           DISPLAY "ERROR OF B".
       END DECLARATIVES.
       M SECTION.
       M-P.
           DISPLAY "IN B".
           GENERATE DTL.
           CALL "GDCC".
           EXIT PROGRAM.
       END PROGRAM GDCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GDCC IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "IN C".
           GENERATE DTL.
           READ GF.
           DISPLAY "RECORD " GF-REC.
           READ GF.
           EXIT PROGRAM.
       END PROGRAM GDCC.
       END PROGRAM GDCA.
