      *>--- conformance-case
      *> id: 2002-GR-14_5_3-p8
      *> rules: [2002-GR-14.5.3-p8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.3 p8 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECLPRF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "DECLTF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD TF.
       01 TF-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON TF.
       D-1.
           DISPLAY "IN D-1".
       D-9.
           DISPLAY "IN D-9".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-1.
           PERFORM D-SEC
           DISPLAY "BACK"
           STOP RUN.
