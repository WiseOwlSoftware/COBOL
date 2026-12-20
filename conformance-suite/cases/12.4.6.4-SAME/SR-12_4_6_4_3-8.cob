      *>--- conformance-case
      *> id: SR-12_4_6_4_3-8
      *> rules: [SR-12.4.6.4.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.4.3 SR8 (SAME clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.40.4 GR8a) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESORT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO "SORTA".
           SELECT WORK-FILE ASSIGN TO "WORKF".
       I-O-CONTROL.
           SAME SORT AREA FOR SORT-A WORK-FILE.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-A.
       01  REC-A PIC X(5).
       FD  WORK-FILE.
       01  WORK-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-A ON ASCENDING KEY REC-A
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE "CHERY" TO REC-A
           RELEASE REC-A
           MOVE "APPLE" TO REC-A
           RELEASE REC-A
           MOVE "BERRY" TO REC-A
           RELEASE REC-A.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-A
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY REC-A
               END-RETURN
           END-PERFORM.
