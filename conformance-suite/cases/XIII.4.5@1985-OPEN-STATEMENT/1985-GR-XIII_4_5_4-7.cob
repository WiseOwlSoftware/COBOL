      *>--- conformance-case
      *> id: 1985-GR-XIII_4_5_4-7
      *> rules: [1985-GR-XIII.4.5.4-7]
      *> accept: [85]
      *> requires: [A.3-33, A.4.11, multiple-file-tape-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.5.4 GR7 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR7 names two uses of the NO REWIND phrase: a. a sequential
      *> single reel/unit file, RPT-FILE; b. a sequential file within a
      *> multiple file tape environment, MFT-2, the second file of the
      *> MULTIPLE FILE TAPE clause (the two are never open together,
      *> §1985:XIII.4.5.4 GR13a). Whether the medium is a reel is the
      *> implementor's, so the status is 00 or 07. Fails if the phrase
      *> is refused for either.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOREWT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWOUT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT MFT-1 ASSIGN TO "RWOUTM1"
               FILE STATUS IS FS1.
           SELECT MFT-2 ASSIGN TO "RWOUTM2"
               FILE STATUS IS FS2.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS MFT-1 MFT-2.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  MFT-1
           REPORT IS RPT1.
       FD  MFT-2
           REPORT IS RPT2.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RPT1.
       01  DTL1 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "FIRST".
       RD  RPT2.
       01  DTL2 TYPE IS DETAIL LINE PLUS 2.
           05  COLUMN 1 PIC X(6) VALUE "SECOND".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE WITH NO REWIND.
           IF FS = "00" OR FS = "07"
               DISPLAY "OPEN SUCCESSFUL".
           INITIATE RPT.
           GENERATE DTL.
           IF LINE-COUNTER OF RPT = 1
               DISPLAY "GENERATED".
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "CLOSE " FS.
           OPEN OUTPUT MFT-1.
           DISPLAY "OPEN MFT-1 " FS1.
           INITIATE RPT1.
           GENERATE DTL1.
           TERMINATE RPT1.
           CLOSE MFT-1.
           DISPLAY "CLOSE MFT-1 " FS1.
           OPEN OUTPUT MFT-2 WITH NO REWIND.
           IF FS2 = "00" OR FS2 = "07"
               DISPLAY "OPEN MFT-2 SUCCESSFUL".
           INITIATE RPT2.
           GENERATE DTL2.
           IF LINE-COUNTER OF RPT2 = 2
               DISPLAY "MFT-2 GENERATED".
           TERMINATE RPT2.
           CLOSE MFT-2.
           DISPLAY "CLOSE MFT-2 " FS2.
           STOP RUN.
