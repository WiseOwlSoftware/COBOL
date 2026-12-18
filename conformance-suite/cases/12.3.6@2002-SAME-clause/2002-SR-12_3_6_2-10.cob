      *>--- conformance-case
      *> id: 2002-SR-12_3_6_2-10
      *> rules: [2002-SR-12.3.6.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.6.2 SR10 (SAME clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESR10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SAMEF1"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "SAMEF2"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF ASSIGN TO "SAMESF".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           SAME SORT AREA FOR SF F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X.
       FD  F2.
       01  F2-REC PIC X.
       SD  SF.
       01  SF-REC.
           05 SF-KEY PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SF ON ASCENDING KEY SF-KEY
               INPUT PROCEDURE IS IN-PARA
               OUTPUT PROCEDURE IS OUT-PARA
           DISPLAY "END"
           STOP RUN.
       IN-PARA.
           MOVE "3" TO SF-KEY
           RELEASE SF-REC
           MOVE "1" TO SF-KEY
           RELEASE SF-REC
           MOVE "2" TO SF-KEY
           RELEASE SF-REC.
       OUT-PARA.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SF-KEY
               END-RETURN
           END-PERFORM.
