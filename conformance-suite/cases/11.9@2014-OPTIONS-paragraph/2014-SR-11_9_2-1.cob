*>--- conformance-case
*> id: 2014-SR-11_9_2-1
*> rules: [2014-SR-11.9.2-1, 2002-SR-11.8.2-1]
*> flag: {kind: syntax, at: [2002, 2014]}
*> control: 2014-SR-11_9_2-1-control
*> source-format: free
*>---
*> §2014:11.9.2 SR1 (§2002:11.8.2 SR1): "One of the separator periods in the general format may be omitted if none of the
*> clauses in the OPTIONS paragraph is specified."
*> No clause is specified, and both periods are omitted. A compiler that takes each of the two as optional accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPTNOP.
OPTIONS PROCEDURE DIVISION. *> <<
MAIN-P.
    DISPLAY "OK"
    STOP RUN.
