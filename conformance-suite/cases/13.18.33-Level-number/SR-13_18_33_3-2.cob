      *>--- conformance-case
      *> id: SR-13_18_33_3-2
      *> rules: [SR-13.18.33.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.33.3 SR2 (Level-number). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTF ASSIGN TO "LVLFD.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUTF.
       01  REC.
           05  GRP.
               49  A-PART PIC X(3).
               49  B-PART PIC X(3).
                   88  B-OK VALUE "XYZ".
           05  C-PART PIC X(2).
       66  AB-REN RENAMES A-PART THRU B-PART.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUTF
           MOVE "ABCXYZ12" TO REC
           DISPLAY AB-REN
           IF B-OK
               DISPLAY "B-OK TRUE"
           ELSE
               DISPLAY "B-OK FALSE"
           END-IF
           DISPLAY C-PART
           WRITE REC
           CLOSE OUTF
           STOP RUN.
