      *>--- conformance-case
      *> id: suite14_accept_variable_length_group_control
      *> rules: [2014-SR-14.9.1.2-6, SR-14.9.1.3-6]
      *> accept: {from: 2014}
      *> requires: [A.4.5, A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:14.9.1.2 SR6 and §2023:14.9.1.3 SR6: "Neither
      *> identifier-1 nor identifier-2 shall reference a
      *> variable-length group."
      *> The control of the refused receivers: F is a group of fixed
      *> length and is accepted in both formats. The transfers stand in
      *> a paragraph no statement reaches, because what they store is
      *> the operator's or the clock's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W081DECB.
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
           ACCEPT F FROM DATE
           STOP RUN.
