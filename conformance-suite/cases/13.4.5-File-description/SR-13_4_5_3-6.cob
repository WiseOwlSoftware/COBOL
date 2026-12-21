      *>--- conformance-case
      *> id: SR-13_4_5_3-6
      *> rules: [SR-13.4.5.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.4.5.3 SR6 (File description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.4.5.3 SR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARFMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO "VFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           FORMAT CHARACTER DATA
           RECORD IS VARYING IN SIZE FROM 1 TO 15 CHARACTERS.
       01  VREC.
           05 V-TEXT PIC X(10).
           05 V-NUM  PIC 9(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE "ABC" TO V-TEXT
           MOVE 42 TO V-NUM
           WRITE VREC
           MOVE "HELLOWORLD" TO V-TEXT
           MOVE 12345 TO V-NUM
           WRITE VREC
           CLOSE VFILE
           OPEN INPUT VFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ VFILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO V-NUM
                       DISPLAY V-TEXT "|" V-NUM
               END-READ
           END-PERFORM
           CLOSE VFILE
           STOP RUN.
