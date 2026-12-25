*>--- conformance-case
*> id: obsolete-2002-communication
*> rules: [2002-GR-A-p2, 2002-GR-8.3.1.1.1-p2, 2002-SR-8.4.5-p7]
*> accept: [2002]
*> flag: {kind: obsolete, at: [2002]}
*> control: obsolete-2002-communication-control
*> requires: [communication-facility-removed-2014]
*> source-format: free
*>---
*> §2002:A p2: the communications facility "is an obsolete
*> element and is to be deleted from the next revision"; a
*> cd-name is marked so in §2002:8.3.1.1.1 p2 and §2002:8.4.5 p7.
*> The marked line has the section header and the entry that
*> declares one.
*> §2002:4.2.12: a warning mechanism is "to indicate use of an
*> obsolete element". The program is legal, runs, and has the
*> element at the marked line alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. OBSELEM.
DATA DIVISION.
COMMUNICATION SECTION. CD CIN FOR INPUT.   *> <<
01  CIN-REC PIC X(87).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
