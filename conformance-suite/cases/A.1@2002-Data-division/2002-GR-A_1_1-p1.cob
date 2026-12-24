*>--- conformance-case
*> id: 2002-GR-A_1_1-p1
*> rules: [2002-GR-A.1.1-p1, 2002-SR-A-p3]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.1 p1: "The communication description entry is followed by none, one, or more record description entries."
*> §2002:A p3: "The communications facility may be used only in a program definition." A program has three communication
*> description entries, followed by none, one and two record description entries. Each record describes the area of its
*> own entry: the status key moved through the entry is found in the last two of the 33 positions of the record. A
*> compiler that refuses an entry with no record or with two, or that gives a record storage of its own, fails or prints
*> another line.
IDENTIFICATION DIVISION.
PROGRAM-ID. CDRECS.
DATA DIVISION.
COMMUNICATION SECTION.
CD  CD-NONE FOR I-O
    STATUS KEY IS N-STAT.
CD  CD-ONE FOR I-O
    STATUS KEY IS O-STAT.
01  O-REC.
    05  O-HEAD  PIC X(31).
    05  O-TAIL  PIC XX.
CD  CD-MORE FOR I-O
    STATUS KEY IS M-STAT.
01  M-REC-1.
    05  M-HEAD  PIC X(30).
    05  M-LAST3 PIC X(3).
01  M-REC-2     PIC X(33).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "N1" TO N-STAT
    MOVE "O1" TO O-STAT
    MOVE "M1" TO M-STAT
    MOVE "E" TO M-LAST3 (1:1)
    DISPLAY "NONE [" N-STAT "]"
    DISPLAY "ONE [" O-TAIL "]"
    DISPLAY "MORE [" M-LAST3 "] [" M-REC-2 (31:3) "]"
    STOP RUN.
