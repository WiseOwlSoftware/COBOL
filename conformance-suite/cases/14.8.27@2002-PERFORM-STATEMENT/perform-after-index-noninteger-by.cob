      *>--- conformance-case
      *> id: perform-after-index-noninteger-by
      *> rules: [1985-SR-VI.6.21.3-7, 2002-SR-14.8.27.2-5,
      *>    2014-SR-14.9.27.2-5, SR-14.9.28.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: perform-after-index-noninteger-by-control
      *>---
      *> The leg of §1985:VI.6.21.3 SR7, §2002:14.8.27.2 SR5,
      *> §2014:14.9.27.2 SR5, §2023:14.9.28.3 SR4: an index-name in the
      *> AFTER phrase, whose BY identifier is no integer item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFAIB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 INDEXED BY IX.
       01 N PIC 9 VALUE 1.
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM P1 VARYING N FROM 1 BY 1 UNTIL N > 2
               AFTER IX FROM 1 BY F UNTIL IX > 2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
