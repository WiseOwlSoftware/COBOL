      *>--- conformance-case
      *> id: GR-14_2_3-4
      *> rules: [GR-14.2.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.2.3 GR4 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:14.2.3
      *> GR4) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       01 C PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           CALL "SUBP" USING A B C
           DISPLAY "A=" A
           DISPLAY "B=" B
           DISPLAY "C=" C
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 W PIC 9.
       01 X PIC 9.
       01 Y PIC 9.
       PROCEDURE DIVISION USING W BY REFERENCE X Y.
           ADD 4 TO W X Y
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
