      *>--- conformance-case
      *> id: switch-off-status-before-on-status-2002
      *> rules: [2002-FMT-12.2.6.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.1: in the entry of a switch the ON STATUS and the
      *> OFF STATUS phrase stand in choice indicators, and
      *> §2002:5.1.5.3 says of these "The alternatives may be specified
      *> in any order." Both programs write OFF STATUS first, P7S1OFF
      *> after the mnemonic-name and P7S1OFB without one.
      *> Each condition-name keeps the status of its own phrase: SET
      *> gives the switch of P7S1OFF both in turn. The status P7S1OFB
      *> finds is the implementor's, but it is one of the two.
      *> Fails if OFF STATUS is taken only after ON STATUS, or if the
      *> first condition-name is taken for the on status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S1OFF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW1
               OFF STATUS IS S1-OFF ON STATUS IS S1-ON.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW1 TO ON
           IF S1-ON DISPLAY "ON: ON" END-IF
           IF S1-OFF DISPLAY "ON: OFF" END-IF
           SET SW1 TO OFF
           IF S1-ON DISPLAY "OFF: ON" END-IF
           IF S1-OFF DISPLAY "OFF: OFF" END-IF
           CALL "P7S1OFB"
           STOP RUN.
       END PROGRAM P7S1OFF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S1OFB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH OFF STATUS IS S2-OFF ON STATUS IS S2-ON.
       PROCEDURE DIVISION.
       MAIN-P.
           IF S2-ON OR S2-OFF DISPLAY "ONE OF THEM" END-IF
           IF S2-ON AND S2-OFF DISPLAY "BOTH" END-IF
           GOBACK.
       END PROGRAM P7S1OFB.
