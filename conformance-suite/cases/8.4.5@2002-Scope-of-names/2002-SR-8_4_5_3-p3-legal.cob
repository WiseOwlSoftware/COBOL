      *>--- conformance-case
      *> id: 2002-SR-8_4_5_3-p3-legal
      *> rules: [2002-SR-8.4.5.3-p3, 2014-SR-8.4.5.3-p5,
      *>    2014-SR-8.4.5.3-p3, 2002-SR-8.4.5.3-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.3 p3 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE1.
       END INTERFACE IFACE1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IFACE1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-REF USAGE OBJECT REFERENCE IFACE1.
       PROCEDURE DIVISION.
           SET OBJ-REF TO NULL
           IF OBJ-REF = NULL
               DISPLAY "MAIN NULL"
           ELSE
               DISPLAY "MAIN NOT NULL"
           END-IF
           CALL "INNERPG"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 INNER-REF USAGE OBJECT REFERENCE IFACE1.
       PROCEDURE DIVISION.
           SET INNER-REF TO NULL
           IF INNER-REF = NULL
               DISPLAY "NESTED NULL"
           ELSE
               DISPLAY "NESTED NOT NULL"
           END-IF
           GOBACK.
       END PROGRAM INNERPG.
       END PROGRAM MAINPG.
