*>--- conformance-case
*> id: pb7722_string_unstring_items_of_variable_length_group
*> rules: [SR-14.9.43.3-11, SR-14.9.48.3-10, 2014-SR-14.9.39.2-11]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7722OK.
      *> The conforming control of the pb7722 refusals.  14.9.43.3 SR11 and 14.9.48.3 SR10
      *> forbid the variable-length GROUP; its elementary items, the dynamic-length one
      *> included, are operands of either statement in every position the refusals use.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V2.
          05 VB PIC X(2) VALUE "ab".
          05 VD PIC X DYNAMIC LENGTH VALUE "q".
       01 X PIC X(6) VALUE "xab,cd".
       01 Y PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACES TO Y
           STRING VB VD DELIMITED BY SIZE INTO Y
           DISPLAY "SENDERS [" Y "]"
           MOVE SPACES TO Y
           STRING X DELIMITED BY VB INTO Y
           DISPLAY "DELIMITER [" Y "]"
           MOVE SPACES TO Y
           UNSTRING X DELIMITED BY "," OR VB INTO Y
           DISPLAY "UNSTRING [" Y "]"
           MOVE SPACES TO Y
           UNSTRING X DELIMITED BY "," INTO Y DELIMITER IN VB
           DISPLAY "DELIMITER IN [" Y "][" VB "]"
           STOP RUN.
