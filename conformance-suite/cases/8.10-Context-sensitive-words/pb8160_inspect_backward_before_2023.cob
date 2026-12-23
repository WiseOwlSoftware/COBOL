      *>--- conformance-case
      *> id: pb8160_inspect_backward_before_2023
      *> rules: [GR-8.10-p1, 2002-GR-8.10-p1, 2014-GR-8.10-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB8160 - the control: BACKWARD is in the list of
      *> COBOL-2023 alone (§2023:E.3.3 item 13), so at COBOL-2002 and
      *> COBOL-2014 it is the data item INSPECT names, and it holds
      *> two A.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BACKWARD PIC X(4) VALUE "ABCA".
       01  N-1 PIC 9 VALUE 0.
       01  E-1 PIC 9/.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT BACKWARD TALLYING N-1 FOR ALL "A"
           MOVE N-1 TO E-1
           DISPLAY E-1
           STOP RUN.
