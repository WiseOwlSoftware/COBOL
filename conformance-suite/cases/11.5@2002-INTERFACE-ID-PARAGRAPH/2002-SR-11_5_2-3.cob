      *>--- conformance-case
      *> id: 2002-SR-11_5_2-3
      *> rules: [2002-SR-11.5.2-3, 2014-GR-11.6-p1, 2014-GR-11.7-p1,
      *>    2002-GR-11.5-p1, 2002-FMT-11.5.1, 2014-FMT-11.6.1,
      *>    2014-FMT-10.6.1, 2002-GR-11.6-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:11.5.2 SR3 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule (4): the test DISPLAYs N, an unedited numeric
      *> item (PIC 9(3)), twice. Also 2002 writes the OBJECT paragraph
      *> as 'OBJECT.' then 'IMPLEMENTS interface-name.'; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * Interface IBASE: declares the method GETVAL.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IBASE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
       END METHOD GETVAL.
       END INTERFACE IBASE.
      * Interface IDERIV inherits IBASE (IBASE does not inherit IDERIV).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IDERIV INHERITS IBASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IBASE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETTWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
       END METHOD GETTWO.
       END INTERFACE IDERIV.
      * Class CIMPL: its objects implement IDERIV.
       IDENTIFICATION DIVISION.
       CLASS-ID. CIMPL INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IDERIV.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS IDERIV.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
           MOVE 42 TO RES
           GOBACK.
       END METHOD GETVAL.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETTWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
           MOVE 7 TO RES
           GOBACK.
       END METHOD GETTWO.
       END OBJECT.
       END CLASS CIMPL.
      * Main program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CIMPL
           INTERFACE IDERIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE IDERIV.
       01 N PIC 9(3) VALUE ZERO.
       01 A PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           INVOKE CIMPL "NEW" RETURNING OBJ
           INVOKE OBJ "GETVAL" RETURNING N
           MOVE N TO A
           DISPLAY A
           INVOKE OBJ "GETTWO" RETURNING N
           MOVE N TO A
           DISPLAY A
           STOP RUN.
       END PROGRAM MAINPROG.
