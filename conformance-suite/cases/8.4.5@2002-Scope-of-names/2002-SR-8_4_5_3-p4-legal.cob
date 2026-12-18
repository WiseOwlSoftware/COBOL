      *>--- conformance-case
      *> id: 2002-SR-8_4_5_3-p4-legal
      *> rules: [2002-SR-8.4.5.3-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.3 p4 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE-A.
       END INTERFACE IFACE-A.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE-B.
       END INTERFACE IFACE-B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IFACE-A
           INTERFACE IFACE-B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OBJ-A USAGE OBJECT REFERENCE IFACE-A.
       01  OBJ-B USAGE OBJECT REFERENCE IFACE-B.
       PROCEDURE DIVISION.
           IF OBJ-A = NULL
               DISPLAY "IFACE-A NULL"
           ELSE
               DISPLAY "IFACE-A SET"
           END-IF
           IF OBJ-B = NULL
               DISPLAY "IFACE-B NULL"
           ELSE
               DISPLAY "IFACE-B SET"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
