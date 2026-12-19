      *>--- conformance-case
      *> id: 2002-SR-8_4_3_2-1
      *> rules: [2002-SR-8.4.3.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.3.2 SR1 (Condition-name). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> Condition-name-1 shall be associated with a switch-name in the
      *> SPECIAL-NAMES paragraph; what the text leaves to the
      *> implementor, which this test does not show: A switch-name is an
      *> implementor-name (8.3.1.1.2). Which switches exist (SWITCH-1 or
      *> none), and the status each has at run time, are the
      *> implementor's choice. A switch-status condition-name cannot be
      *> written without naming one; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "Y".
          88 FLAG-ON  VALUE "Y".
          88 FLAG-OFF VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FLAG-ON AND NOT FLAG-OFF
               DISPLAY "CONSISTENT"
           ELSE
               DISPLAY "INCONSISTENT"
           END-IF
           SET FLAG-OFF TO TRUE
           IF FLAG-OFF
               DISPLAY "OFF"
           ELSE
               DISPLAY "NOT OFF"
           END-IF
           STOP RUN.
