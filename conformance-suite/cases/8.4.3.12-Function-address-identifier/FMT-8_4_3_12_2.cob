      *>--- conformance-case
      *> id: FMT-8_4_3_12_2
      *> rules: [FMT-8.4.3.12.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.12.2 (Function-address-identifier). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.60.2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * USER-DEFINED FUNCTION AND MAIN PROGRAM
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLEIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 2
           GOBACK.
       END FUNCTION DOUBLEIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLEIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO DOUBLEIT.
       01 N PIC 9(4) VALUE 21.
       PROCEDURE DIVISION.
           SET FP TO ADDRESS OF FUNCTION DOUBLEIT
           IF FP NOT = NULL
               DISPLAY "NOT NULL"
           ELSE
               DISPLAY "NULL"
           END-IF
           DISPLAY FUNCTION DOUBLEIT(N)
           STOP RUN.
       END PROGRAM MAINP.
