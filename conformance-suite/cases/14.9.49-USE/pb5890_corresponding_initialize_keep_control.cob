      *>--- conformance-case
      *> id: pb5890_corresponding_initialize_keep_control
      *> rules: [SR-14.9.49.3-11]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.49.3 SR11: "A USE BEFORE REPORTING procedure
      *> shall not alter the value of any control data item." CTL, the
      *> control data item of R1, is the first item of GRP, and no
      *> statement of the procedure stores into it (kb/Work PB5890):
      *> MOVE, ADD and SUBTRACT CORRESPONDING store only the pairs OTH
      *> and OTA ("Data items within identifier-3 are selected to be
      *> moved to selected data items within identifier-4",
      *> §2023:14.9.25.4 GR11); SRC has no CTL. INITIALIZE GRP
      *> REPLACING NUMERIC DATA stores an item only if "the category of
      *> the elementary data item is one of the categories specified in
      *> the REPLACING phrase" (§2023:14.9.20.4 GR5c.2), and CTL is
      *> alphanumeric. A compiler that refuses lines 56 to 60 fails.
      *> Expected, per GENERATE: CNT + 1; MOVE CORR sets OTH 0005 and
      *> OTA QQQ; ADD CORR adds 5 to the numeric pair (0010); SUBTRACT
      *> CORR takes it back (0005); INITIALIZE BY 7 then BY 0 leaves
      *> OTH 0000; CTL keeps AA, then BB after the MOVE of M-1. The
      *> declarative "is invoked just before the named report group is
      *> produced" (§2023:14.9.49.4 GR8), once per GENERATE DE1, so
      *> CNT ends at 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5890K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB5890K.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  CTL   PIC X(2) VALUE "AA".
           05  OTH   PIC 9(4) VALUE 0.
           05  OTA   PIC X(3) VALUE "ZZZ".
       01  SRC.
           05  OTH   PIC 9(4) VALUE 5.
           05  OTA   PIC X(3) VALUE "QQQ".
       01  CNT   PIC 9 VALUE 0.
       01  OTH-E1 PIC ZZZ9.
       01  CNT-E PIC X.
       REPORT SECTION.
       RD  R1 CONTROL IS CTL PAGE LIMIT 20.
       01  DE1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) SOURCE CTL.
           03  COLUMN 4 PIC 9(4) SOURCE OTH OF GRP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
           USE BEFORE REPORTING DE1.
       U1-P.
           ADD 1 TO CNT.
           MOVE CORRESPONDING SRC TO GRP.
           ADD CORRESPONDING SRC TO GRP.
           SUBTRACT CORRESPONDING SRC FROM GRP.
           INITIALIZE GRP REPLACING NUMERIC DATA BY 7.
           INITIALIZE GRP REPLACING NUMERIC DATA BY 0.
           MOVE OTH OF GRP TO OTH-E1
           DISPLAY "USE " CTL " " OTH-E1 " " OTA OF GRP.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DE1.
           MOVE "BB" TO CTL.
           GENERATE DE1.
           TERMINATE R1.
           CLOSE RPT.
           MOVE CNT TO CNT-E
           DISPLAY "END " CNT-E " " CTL.
           STOP RUN.
