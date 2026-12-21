      *>--- conformance-case
      *> id: SR-12_4_6_4_3-1
      *> rules: [SR-12.4.6.4.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.4.3 SR1 (SAME clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "S1WORK".
           SELECT S2 ASSIGN TO "S2WORK".
       I-O-CONTROL.
           SAME SORT-MERGE AREA FOR S1 S2.
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 S1-REC PIC X(3).
       SD S2.
       01 S2-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT S1 ON ASCENDING KEY S1-REC
               INPUT PROCEDURE IS IN1-SEC
               OUTPUT PROCEDURE IS OUT1-SEC
           SORT S2 ON DESCENDING KEY S2-REC
               INPUT PROCEDURE IS IN2-SEC
               OUTPUT PROCEDURE IS OUT2-SEC
           STOP RUN.
       IN1-SEC SECTION.
       IN1-PARA.
           MOVE "CCC" TO S1-REC
           RELEASE S1-REC
           MOVE "AAA" TO S1-REC
           RELEASE S1-REC
           MOVE "BBB" TO S1-REC
           RELEASE S1-REC.
       OUT1-SEC SECTION.
       OUT1-PARA.
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               RETURN S1
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY S1-REC
               END-RETURN
           END-PERFORM.
       IN2-SEC SECTION.
       IN2-PARA.
           MOVE "BBB" TO S2-REC
           RELEASE S2-REC
           MOVE "AAA" TO S2-REC
           RELEASE S2-REC
           MOVE "CCC" TO S2-REC
           RELEASE S2-REC.
       OUT2-SEC SECTION.
       OUT2-PARA.
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               RETURN S2
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY S2-REC
               END-RETURN
           END-PERFORM.
