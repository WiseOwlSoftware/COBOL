*>--- conformance-case
*> id: 2002-GR-A_2_5_3-4
*> rules: [2002-GR-A.2.5.3-4, 2002-GR-A.2.5.3-5]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*>---
*> §2002:A.2.5.3 GR4: "the NO DATA phrase, if specified, is ignored and control is transferred to the end of the RECEIVE
*> statement or, if the WITH DATA phrase is specified, to imperative-statement-2" §2002:A.2.5.3 GR5: "the RECEIVE
*> operation is terminated with the indication that action is complete and control is transferred to
*> imperative-statement-1" Whether there is data depends on the message control system, but the control does not:
*> exactly one of the two phrases is executed, once, and then control goes to the end of the RECEIVE statement, or where
*> the GO TO of the phrase says. With status 20, a queue that is unknown, control goes as if data had been made
*> available (GR5c), to the WITH DATA phrase. A compiler that executes both phrases or none, or a run time that waits
*> although NO DATA is written, prints other lines or does not end.
*> SUITE-NONE-Q is a queue that no message control system knows. Its RECEIVE has the NO DATA phrase and no WITH DATA
*> phrase: "control is then transferred as if data had been made available" (GR5c), so NO DATA "is ignored and control
*> is transferred to the end of the RECEIVE statement". A compiler that executes NO DATA there prints NO DATA RAN.
*> The next RECEIVE of that queue has neither phrase. GR5b suspends the run unit until data is made available, but for an
*> unknown queue GR5c transfers control all the same: the program goes on and prints NO WAIT 20. A run time that waits for
*> a queue that is unknown does not end.
IDENTIFICATION DIVISION.
PROGRAM-ID. ONEBRNCH.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  BUF PIC X(5).
01  TRACE-LINE PIC X(8) VALUE SPACES.
COMMUNICATION SECTION.
CD  ICD FOR INPUT
    SYMBOLIC QUEUE IS I-Q
    SYMBOLIC SUB-QUEUE-1 IS I-Q1
    SYMBOLIC SUB-QUEUE-2 IS I-Q2
    SYMBOLIC SUB-QUEUE-3 IS I-Q3
    MESSAGE DATE IS I-DATE
    MESSAGE TIME IS I-TIME
    SYMBOLIC SOURCE IS I-SRC
    TEXT LENGTH IS I-LEN
    END KEY IS I-END
    STATUS KEY IS I-STAT
    MESSAGE COUNT IS I-CNT.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE SPACES TO I-Q1 I-Q2 I-Q3
    MOVE "Q1" TO I-Q
    MOVE "S1" TO I-SRC
    MOVE "ZZ" TO I-STAT
    RECEIVE ICD MESSAGE INTO BUF
        NO DATA MOVE "N" TO TRACE-LINE (1:1)
        WITH DATA MOVE "D" TO TRACE-LINE (2:1)
    END-RECEIVE
    IF TRACE-LINE = "N" OR " D"
        DISPLAY "ONE BRANCH"
    ELSE
        DISPLAY "BRANCHES [" TRACE-LINE "]"
    END-IF
    IF I-STAT = "20" AND TRACE-LINE NOT = " D"
        DISPLAY "UNKNOWN QUEUE TAKES NO DATA"
    ELSE
        DISPLAY "STATUS AND BRANCH AGREE"
    END-IF
    MOVE "SUITE-NONE-Q" TO I-Q
    RECEIVE ICD MESSAGE INTO BUF
        NO DATA DISPLAY "NO DATA RAN"
    END-RECEIVE
    DISPLAY "END OF RECEIVE " I-STAT
    MOVE "ZZ" TO I-STAT
    RECEIVE ICD MESSAGE INTO BUF
    END-RECEIVE
    DISPLAY "NO WAIT " I-STAT
    MOVE "Q1" TO I-Q
    MOVE SPACES TO TRACE-LINE
    RECEIVE ICD MESSAGE INTO BUF
        NO DATA GO TO NO-DATA-PARA
        WITH DATA GO TO DATA-PARA
    END-RECEIVE
    DISPLAY "NEITHER GO TO RAN"
    STOP RUN.
NO-DATA-PARA.
    DISPLAY "GO TO OF ONE BRANCH"
    STOP RUN.
DATA-PARA.
    DISPLAY "GO TO OF ONE BRANCH"
    STOP RUN.
