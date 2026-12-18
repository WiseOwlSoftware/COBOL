      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-27
      *> rules: [2002-GR-A.1.2.3-27]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR27 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTIME.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN           PIC 99.
       COMMUNICATION SECTION.
       CD COMM-IN FOR INPUT.
       01 IN-REC.
          02 IN-QUEUE      PIC X(12).
          02 IN-SUBQ-1     PIC X(12).
          02 IN-SUBQ-2     PIC X(12).
          02 IN-SUBQ-3     PIC X(12).
          02 IN-MDATE      PIC 9(6).
          02 IN-MTIME      PIC 9(8).
          02 IN-SOURCE     PIC X(12).
          02 IN-TEXT-LEN   PIC 9(4).
          02 IN-END-KEY    PIC X.
          02 IN-STATUS     PIC XX.
          02 IN-MSG-COUNT  PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH (IN-MTIME) TO WS-LEN
           DISPLAY "TIME LEN " WS-LEN
           STOP RUN.
