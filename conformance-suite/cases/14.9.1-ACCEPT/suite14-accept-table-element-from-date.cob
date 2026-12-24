      *>--- conformance-case
      *> id: suite14-accept-table-element-from-date
      *> rules: [2014-SR-14.9.1.2-6, SR-14.9.1.3-6]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_accept_variable_length_group_control
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:14.9.1.2 SR6 and §2023:14.9.1.3 SR6: "Neither
      *> identifier-1 nor identifier-2 shall reference a
      *> variable-length group."
      *> Identifier-2 is E (2), one occurrence of a table whose element
      *> holds a dynamic-length elementary item, so the operand is a
      *> variable-length group (§2014:8.5.1.9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W98CB08A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 TD PIC X DYNAMIC LENGTH LIMIT 4.
          05 TX PIC X(2).
       01 F.
          05 FA PIC X(6).
       01 V TYPE T.
       01 G.
          05 E OCCURS 3.
             10 ED PIC X DYNAMIC LENGTH LIMIT 4.
             10 EX PIC X(2).
       01 C.
          05 CE PIC X(2) OCCURS DYNAMIC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "TRANSLATED"
           STOP RUN.
       NOT-REACHED.
           ACCEPT F
<<         ACCEPT E (2) FROM DATE
           STOP RUN.
