      *>--- conformance-case
      *> id: GR-14_9_33_4-1
      *> rules: [GR-14.9.33.4-1, DOC-A.4.12-1, 2014-GR-14.9.31.3-1]
      *> accept: {from: 2014}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.33.4 GR1 (RESUME statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.33.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RESF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F IS GLOBAL.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       F-PARA.
           DISPLAY "DECL"
           PERFORM R-PARA
           DISPLAY "POST-RESUME".
       R-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-NEVER.
       R-PARA.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           CALL "INNP"
           CLOSE F
           DISPLAY "END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNP.
       PROCEDURE DIVISION.
       INNER-PARA.
           READ F
           DISPLAY "INNER-AFTER"
           GOBACK.
       END PROGRAM INNP.
       END PROGRAM OUTP.
