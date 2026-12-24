*>--- conformance-case
*> id: pb5577-content-entry-under-constant-record
*> rules: [SR-13.18.63.3-25, 2014-SR-13.18.63.2-9]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb5577-content-entry-under-constant-record-ok
*> requires: [A.4.14]
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR25: "A format 3, 4, or 5 VALUE clause shall not
      *> be specified in any data description entry that contains the
      *> CONSTANT RECORD clause, or in any data description entry
      *> subordinate to a data description entry that contains the CONSTANT
      *> RECORD clause." (§2014:13.18.63.2 SR9 says the same.)
      *> This leg: a format 5 (content-validation) entry under a CONSTANT
      *> RECORD.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5577CR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CR CONSTANT RECORD.
    05 X PIC X VALUE "A".
    88 VALUE "A" IS VALID. *> <<
PROCEDURE DIVISION.
MAIN.
    DISPLAY "DONE"
    STOP RUN.
