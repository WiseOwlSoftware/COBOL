      *>--- conformance-case
      *> id: 2002-SR-8_4_5_3-p2-legal
      *> rules: [2002-SR-8.4.5.3-p2, 2014-SR-8.4.5.3-p2, SR-8.4.6.4-p2,
      *>    GR-8.3.2.2.17-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.3 p2 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:8.4.6.4 p2 and §2023:8.3.2.2.17 are the same rules.
      *> Fails if two classes of different names are refused, or a name
      *> identifies the other class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLSA
           CLASS CLSB.
       PROCEDURE DIVISION.
           INVOKE CLSA "SHOW"
           INVOKE CLSB "SHOW"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLSA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "FROM CLSA".
       END METHOD SHOW.
       END FACTORY.
       END CLASS CLSA.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLSB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "FROM CLSB".
       END METHOD SHOW.
       END FACTORY.
       END CLASS CLSB.
