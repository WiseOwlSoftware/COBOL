      *>--- conformance-case
      *> id: SR-12_4_6_4_3-6
      *> rules: [SR-12.4.6.4.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.4.3 SR6 (SAME clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SD1 ASSIGN TO "SD1WK".
           SELECT SD2 ASSIGN TO "SD2WK".
       I-O-CONTROL.
           SAME RECORD AREA FOR SD1 SD2
           SAME SORT AREA FOR SD1 SD2.
       DATA DIVISION.
       FILE SECTION.
       SD  SD1.
       01  S1-REC.
           05 S1-KEY PIC X(3).
       SD  SD2.
       01  S2-REC.
           05 S2-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SD1 ON DESCENDING KEY S1-KEY
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       IN-P.
           MOVE "AAA" TO S1-KEY
           RELEASE S1-REC
           MOVE "CCC" TO S1-KEY
           RELEASE S1-REC
           MOVE "BBB" TO S1-KEY
           RELEASE S1-REC.
       OUT-P.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SD1
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY S1-KEY " " S2-KEY
               END-RETURN
           END-PERFORM.
