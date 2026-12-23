      *>--- conformance-case
      *> id: GR-14_9_24_4-4
      *> rules: [GR-14.9.24.4-4, 2014-GR-14.9.23.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.4 GR4 (MERGE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "MRGF1.DAT".
           SELECT F2 ASSIGN TO "MRGF2.DAT".
           SELECT SW ASSIGN TO "MRGSW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       FD F2.
       01 R2 PIC X(3).
       SD SW.
       01 SR.
          05 SK PIC X.
          05 SDAT PIC XX.
       WORKING-STORAGE SECTION.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A1X" TO R1
           WRITE R1
           MOVE "A1Y" TO R1
           WRITE R1
           MOVE "B1Z" TO R1
           WRITE R1
           CLOSE F1
           OPEN OUTPUT F2
           MOVE "A2X" TO R2
           WRITE R2
           MOVE "B2Y" TO R2
           WRITE R2
           CLOSE F2
           MERGE SW ON ASCENDING KEY SK
               USING F2 F1
               OUTPUT PROCEDURE IS SHOW-IT
           STOP RUN.
       SHOW-IT.
           PERFORM UNTIL EOF-FLAG = "Y"
              RETURN SW
                 AT END MOVE "Y" TO EOF-FLAG
                 NOT AT END DISPLAY SR
              END-RETURN
           END-PERFORM.
