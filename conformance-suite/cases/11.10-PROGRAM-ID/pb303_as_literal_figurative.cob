*>--- conformance-case
*> id: pb303_as_literal_figurative
*> rules: [SR-11.10.3-1, 2014-SR-11.10.2-1, 2002-SR-11.9.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb303_as_literal_figurative-control
*> source-format: free
*>---
       *> kb/Work PB303 - ISO 11.10.3 syntax rule 1: "Literal-1 shall be an alphanumeric
       *> literal or a national literal and shall be neither a figurative constant nor a
       *> zero-length literal."  SPACE is a figurative constant (ISO 8.3.3.6), so the AS
       *> phrase may not carry it.  COBOL1794 is the ONE screen every AS site shares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303FIG AS SPACE. *> <<
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
