*>--- conformance-case
*> id: pb551-condition-name-under-constant-record-ok
*> rules: [SR-13.18.63.3-25, 2014-SR-13.18.63.2-9]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> The control of pb551-condition-name-under-constant-record: the
      *> same program without the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. C22A002E33.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CR CONSTANT RECORD.
    05 X PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "DONE"
    STOP RUN.
