      *>--- conformance-case
      *> id: 2002-RV-15_23-p1
      *> rules: [2002-RV-15.23-p1, 2014-RV-15.6-T22.19,
      *>    2014-RV-15.25-p1, 2002-RV-15.23.2-1, 2002-RV-15.5-T22.18]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.23 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:15.23 p1: "The EXCEPTION-FILE function returns an
      *> alphanumeric character string that is the I-O status value and
      *> file-name of the file connector, if any, associated with the
      *> last exception status."  §2002:15.23.1 prints no argument list,
      *> so the '(' after the name is a reference modifier
      *> (§2002:8.4.2.2.2 SR4 makes it an argument list only "if a
      *> function's definition permits arguments"; kb/Work PB7258).
      *> The exception is the at end condition of a READ with no AT END
      *> phrase (I-O status '10', EC-I-O-AT-END, non-fatal), so after the
      *> declarative control returns to the statement after the READ
      *> (§2002:14.8.45.3 GR7). The draft read a file it never opened
      *> (status '47', fatal), where what follows the declarative is the
      *> implementor's (§2002:14.8.45.3 GR7, B.1 item 181).
      *> DERIVATION.  EXCEPTION-FILE is '10' followed by the SELECT
      *> name MYFILE (§2002:15.23.2 RV1b): (1:2) is 10, (3:6) is MYFILE.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXFILE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MYFILE ASSIGN TO "MYFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  MYFILE.
       01  MY-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON MYFILE.
       IO-ERR-PARA.
           DISPLAY FUNCTION EXCEPTION-FILE (1:2)
           DISPLAY FUNCTION EXCEPTION-FILE (3:6).
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT MYFILE
           CLOSE MYFILE
           OPEN INPUT MYFILE
           READ MYFILE
           DISPLAY WS-FS
           CLOSE MYFILE
           DISPLAY "DONE"
           STOP RUN.
