      *>--- conformance-case
      *> id: 2002-SR-A_2_3_2-1
      *> rules: [2002-SR-A.2.3.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.3.2 SR1 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENABIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG                  PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 CD-IN-REC                PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               ENABLE INPUT CD-IN WITH KEY "SECRET"
           END-IF
           DISPLAY "ENABLE INPUT WITH INPUT CD ACCEPTED"
           STOP RUN.
