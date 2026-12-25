*>--- conformance-case
*> id: pb5577-content-entry-under-constant-record-ok
*> rules: [SR-13.18.63.3-25, 2014-SR-13.18.63.2-9]
*> accept: {from: 2014}
*> requires: [A.4.14]
*> source-format: free
*>---
      *> The control of pb5577-content-entry-under-constant-record: the
      *> same program without the violation, accepted.
      *> The marked line: the same entry stands outside the constant record, where the rule allows it.
IDENTIFICATION DIVISION.
PROGRAM-ID. C213D00778.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CR CONSTANT RECORD.
    05 X PIC X VALUE "A".
01 Y PIC X.
    88 VALUE "A" IS VALID. *> <<
PROCEDURE DIVISION.
MAIN.
    DISPLAY "DONE"
    STOP RUN.
