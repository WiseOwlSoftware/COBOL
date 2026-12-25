      *>--- conformance-case
      *> id: perform-after-noninteger-from-index
      *> rules: [1985-SR-VI.6.21.3-8, 2002-SR-14.8.27.2-6,
      *>    2014-SR-14.9.27.2-6, SR-14.9.28.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: perform-after-noninteger-from-index-control
      *>---
      *> The leg of §1985:VI.6.21.3 SR8, §2002:14.8.27.2 SR6,
      *> §2014:14.9.27.2 SR6, §2023:14.9.28.3 SR5: the identifier of
      *> the AFTER phrase is no integer item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFAFI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 INDEXED BY IX.
       01 N PIC 9 VALUE 1.
       01 M PIC 9 VALUE 1.
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 1.
           PERFORM P1 VARYING N FROM 1 BY 1 UNTIL N > 2
<<             AFTER F FROM IX BY 1 UNTIL F > 2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
