      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_31
      *> rules: [2002-GR-14.5.12.1.5-T14.31, 2014-GR-14.6.12.1.5-T14.41]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 31: "EC-I-O-LINAGE | Fatal | The
      *> value of a LINAGE data-item is not within the required range",
      *> and §2014:14.6.12.1.5 Table 14 row 41: "EC-I-O-LINAGE | Fatal |
      *> The value of a data item referenced in the LINAGE clause is not
      *> within the required range".
      *> THE CONDITION. The page size is the value of PG-LEN "At the
      *>  completion of an OPEN statement with the OUTPUT phrase", it
      *>  "shall be greater than zero" and it is 0, so "the
      *>  EC-I-O-LINAGE exception condition is set to exist"
      *>  (§2002:13.16.32.3 GR6, §2014:13.18.34.3 GR6).
      *> THE NAME. Its checking is on and the declarative names it, so
      *>  "the associated declarative is executed" (§2002:14.5.12.1.2
      *>  GR2, §2014:14.6.12.1.2 GR2) and FUNCTION EXCEPTION-STATUS
      *>  is that exception-name.
      *> THE CATEGORY. The declarative completes normally, and for a
      *>  fatal condition "the execution of the run unit is terminated
      *>  abnormally" (the same rule): AFTER OPEN is not displayed.
      *>  After a non-fatal one execution would continue.
      *> The FILE STATUS item leaves the condition as the one thing that
      *>  can end the run unit: without the TURN directive, or with a
      *>  compiler that never raises the condition, the program goes on
      *>  past the OPEN and displays AFTER OPEN.
       >>TURN EC-I-O-LINAGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINEXC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "LINOUT"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD PRT LINAGE IS PG-LEN LINES.
       01 PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 PG-LEN PIC 9(2) VALUE 0.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       LINAGE-RAISED SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LINAGE.
       LINAGE-RAISED-P.
           IF FUNCTION EXCEPTION-STATUS = "EC-I-O-LINAGE"
               DISPLAY "DECLARATIVE EC-I-O-LINAGE"
           ELSE
               DISPLAY "DECLARATIVE OTHER"
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE OPEN"
           OPEN OUTPUT PRT
           DISPLAY "AFTER OPEN"
           CLOSE PRT
           STOP RUN.
