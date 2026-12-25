      *>--- conformance-case
      *> id: 1985-SR-IV_6_4_2_2_2-p1
      *> rules: [1985-SR-IV.6.4.2.2.2-p1]
      *> files: [P05CPY]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-IV_6_4_2_2_2-p1-control
      *>---
      *> §1985:IV.6.4.2.2.2 p1: "A compiler directing sentence is a
      *> single compiler directing statement terminated by the
      *> separator period." The COPY statement of the marked line has
      *> no period, and another statement follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P06DNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A  PIC X(8) VALUE "ORIGINAL".
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY P05CPY DISPLAY "DONE".
           STOP RUN.
