*>--- conformance-case
*> id: message-tag-refused-merge-key
*> rules: [SR-14.9.24.3-4]
*> source-format: free
*> requires: [A.3-4]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: message-tag-refused-merge-key-control
*>---
      *> kb/Work PB4740 review R1-3 - A MERGE KEY OF CLASS MESSAGE-TAG IS REFUSED BY §2023:14.9.24.3 SR4c.
      *>   cite.py --check 14.9.24.3 "Key data items shall not be of the class boolean, message-tag, object, or
      *>     pointer." -> OK §2023:14.9.24.3 SR4c
      *> The MERGE twin of message-tag-refused-sort-file-key: SMT is a level-1 USAGE MESSAGE-TAG record of the SD. Its
      *> size is the implementor's, so the merged records go to an output procedure: a GIVING file would need records
      *> as large as the largest of the SD (SR12).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTMERGEK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "mtmergek.tmp".
           SELECT MI1 ASSIGN TO "mtmergek1.dat".
           SELECT MI2 ASSIGN TO "mtmergek2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SMT USAGE MESSAGE-TAG.
       01 SMK PIC 9(8).
       FD MI1.
       01 M1R PIC X(8).
       FD MI2.
       01 M2R PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT MI1 MI2
           CLOSE MI1 MI2
           MERGE SW ASCENDING KEY SMT USING MI1 MI2  *> <<
               OUTPUT PROCEDURE IS PO
           STOP RUN.
       PO.
           DISPLAY "PO".
