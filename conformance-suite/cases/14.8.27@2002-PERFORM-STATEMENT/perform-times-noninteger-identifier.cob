      *>--- conformance-case
      *> id: perform-times-noninteger-identifier
      *> rules: [2002-SR-14.8.27.2-2, 1985-SR-VI.6.21.3-4,
      *>    1985-GR-III.2-L2.2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85, 2002], why: "the PICTURE of the
      *>    item and the PERFORM statement are in the program"}
      *> control: perform-times-noninteger-identifier-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFTNI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM P1 F TIMES.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
