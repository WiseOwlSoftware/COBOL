      *>--- conformance-case
      *> id: 2002-GR-A_1_2_5-TA_2
      *> rules: [2002-GR-A.1.2.5-TA.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.5 Table A.2 (Communication description entry). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: The 2002 text does not say which
      *> symbolic destinations the MCS knows or has enabled. Can any
      *> program force an error key value (such as 1 for 'Symbolic
      *> destination unknown') as observable output? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ERRKEY.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT.
       01 OUT-REC.
          05 OUT-DEST-COUNT PIC 9(4).
          05 OUT-TEXT-LEN   PIC 9(4).
          05 OUT-STATUS     PIC XX.
          05 OUT-ERR        PIC X.
             88 ERR-NONE        VALUE "0".
             88 ERR-UNKNOWN     VALUE "1".
             88 ERR-DISABLED    VALUE "2".
             88 ERR-NO-PARTIAL  VALUE "4".
             88 ERR-ALREADY     VALUE "5".
             88 ERR-CAPACITY    VALUE "6".
             88 ERR-RESERVED    VALUE "7" THRU "9".
             88 ERR-IMPL        VALUE "A" THRU "Z".
          05 OUT-SYM-DEST   PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "0" TO OUT-ERR
           PERFORM SHOW-ERR
           MOVE "1" TO OUT-ERR
           PERFORM SHOW-ERR
           MOVE "2" TO OUT-ERR
           PERFORM SHOW-ERR
           MOVE "4" TO OUT-ERR
           PERFORM SHOW-ERR
           MOVE "5" TO OUT-ERR
           PERFORM SHOW-ERR
           MOVE "6" TO OUT-ERR
           PERFORM SHOW-ERR
           MOVE "8" TO OUT-ERR
           PERFORM SHOW-ERR
           STOP RUN.
       SHOW-ERR.
           EVALUATE TRUE
             WHEN ERR-NONE
               DISPLAY OUT-ERR " NO ERROR"
             WHEN ERR-UNKNOWN
               DISPLAY OUT-ERR " DESTINATION UNKNOWN"
             WHEN ERR-DISABLED
               DISPLAY OUT-ERR " DESTINATION DISABLED"
             WHEN ERR-NO-PARTIAL
               DISPLAY OUT-ERR " NO PARTIAL MESSAGE"
             WHEN ERR-ALREADY
               DISPLAY OUT-ERR " ALREADY ENABLED/DISABLED"
             WHEN ERR-CAPACITY
               DISPLAY OUT-ERR " QUEUE CAPACITY EXCEEDED"
             WHEN ERR-RESERVED
               DISPLAY OUT-ERR " RESERVED"
             WHEN OTHER
               DISPLAY OUT-ERR " OTHER"
           END-EVALUATE.
