*>--- conformance-case
*> id: default-on-message-tag-item-ok
*> rules: [SR-13.18.17.3-1]
*> accept: {from: 2023}
*> requires: [A.4.14]
*> source-format: free
*>---
      *> The control of default-on-message-tag-item: the same program
      *> without the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. C236FE6A61.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 M PIC X DEFAULT NONE. *> <<
PROCEDURE DIVISION.
    CONTINUE.
    STOP RUN.
