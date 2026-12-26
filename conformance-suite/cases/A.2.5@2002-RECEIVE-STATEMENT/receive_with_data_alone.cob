*>--- conformance-case
*> id: receive_with_data_alone
*> rules: [2002-GR-A.2.5.3-4]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*>---
*> §2002:A.2.5.3 GR4: "the NO DATA phrase, if specified, is ignored and control is transferred to the end of the RECEIVE
*> statement or, if the WITH DATA phrase is specified, to imperative-statement-2", and "upon completion of the execution of
*> imperative-statement-2, control is transferred to the end of the RECEIVE statement". Here the NO DATA phrase is left out
*> and the WITH DATA phrase stands alone.
*> SUITE-NONE-Q is a queue that no message control system knows: "the appropriate status key code is stored and control is
*> then transferred as if data had been made available" (GR5c), with the status 20. So the statement of WITH DATA runs once,
*> and then the statement after END-RECEIVE.
*> Fails if a compiler generates the branch on data only where NO DATA is written: WITH DATA RAN is missing.
IDENTIFICATION DIVISION.
PROGRAM-ID. WITHDATA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  BUF PIC X(5).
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
    MOVE "SUITE-NONE-Q" TO I-Q
    MOVE "ZZ" TO I-STAT
    RECEIVE ICD MESSAGE INTO BUF
        WITH DATA DISPLAY "WITH DATA RAN"
    END-RECEIVE
    DISPLAY "END OF RECEIVE " I-STAT
    STOP RUN.
