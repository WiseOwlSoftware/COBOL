      *>--- conformance-case
      *> id: SR-13_16_3-23
      *> rules: [SR-13.16.3-23]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR23 (Data description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-A.
           05  FLAG-A          PIC X VALUE "Y".
               88  IS-ON       VALUE "Y".
       01  REC-B.
           05  FLAG-B          PIC X VALUE "N".
               88  IS-ON       VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF IS-ON OF FLAG-A
               DISPLAY "A ON"
           ELSE
               DISPLAY "A OFF"
           END-IF
           IF IS-ON OF FLAG-B
               DISPLAY "B ON"
           ELSE
               DISPLAY "B OFF"
           END-IF
           SET IS-ON OF REC-B TO TRUE
           DISPLAY FLAG-B
           IF IS-ON OF FLAG-B
               DISPLAY "B ON"
           ELSE
               DISPLAY "B OFF"
           END-IF
           STOP RUN.
