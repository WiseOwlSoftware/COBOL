*>--- conformance-case
*> id: 2002-GR-6-1-last-string
*> rules: [2002-GR-6-1, 2014-GR-6.1-1, GR-6.1-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:6 GR1 d): the last character-string of a compilation group is
*> treated as followed by a separator space. This file ends with the
*> separator period of STOP RUN and no line terminator, so the period
*> is a separator only by that implied space.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6LASTST.
PROCEDURE DIVISION.
DISPLAY "LAST OK"
STOP RUN.