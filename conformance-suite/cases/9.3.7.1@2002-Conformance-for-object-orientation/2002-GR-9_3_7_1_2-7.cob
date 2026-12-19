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
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Corresponding parameters of SHOW in IGREET and in
      *> GREETER's instance interface are both of strongly-typed group
      *> type T-REC, so both are of the same type and the INVOKE passes
      *> WS-REC; by scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       OBJECT.
           IMPLEMENTS IGREET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E-N PIC Z9.
       LINKAGE SECTION.
       COPY TREC.
       01 LS-REC TYPE T-REC.
       PROCEDURE DIVISION USING LS-REC.
           MOVE N OF LS-REC TO E-N
           DISPLAY A OF LS-REC " " E-N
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
       01 E-N PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO A OF WS-REC
           MOVE 17 TO N OF WS-REC
           INVOKE GREETER "NEW" RETURNING OBJ
           INVOKE OBJ "SHOW" USING WS-REC
           MOVE N OF WS-REC TO E-N
           DISPLAY E-N
           STOP RUN.
       END PROGRAM MAINPROG.
