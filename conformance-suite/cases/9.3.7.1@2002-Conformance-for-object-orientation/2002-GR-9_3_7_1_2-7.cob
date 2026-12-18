      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-7
      *> rules: [2002-GR-9.3.7.1.2-7]
      *> accept: [2002]
      *> files: [TREC.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 GR7 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IGREET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       COPY TREC.
       01 LS-REC TYPE T-REC.
       PROCEDURE DIVISION USING LS-REC.
       END METHOD SHOW.
       END INTERFACE IGREET.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IGREET.
       IDENTIFICATION DIVISION.
       OBJECT IMPLEMENTS IGREET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       COPY TREC.
       01 LS-REC TYPE T-REC.
       PROCEDURE DIVISION USING LS-REC.
           DISPLAY A OF LS-REC " " N OF LS-REC
           MOVE 42 TO N OF LS-REC
           EXIT METHOD.
       END METHOD SHOW.
       END OBJECT.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER
           INTERFACE IGREET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY TREC.
       01 OBJ USAGE OBJECT REFERENCE IGREET.
       01 WS-REC TYPE T-REC.
       PROCEDURE DIVISION.
           MOVE "ABC" TO A OF WS-REC
           MOVE 7 TO N OF WS-REC
           INVOKE GREETER "NEW" RETURNING OBJ
           INVOKE OBJ "SHOW" USING WS-REC
           DISPLAY N OF WS-REC
           STOP RUN.
       END PROGRAM MAINPROG.
