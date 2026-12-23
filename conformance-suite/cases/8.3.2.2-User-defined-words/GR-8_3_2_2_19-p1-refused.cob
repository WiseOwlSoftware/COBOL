      *>--- conformance-case
      *> id: GR-8_3_2_2_19-p1-refused
      *> rules: [GR-8.3.2.2.19-p1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "an undeclared procedure-name is found at compile time"}
      *> control: GR-8_3_2_2_19-p1
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2.19: only 00123 exists, so PERFORM 123 names no
      *> procedure. Control: GR-8_3_2_2_19-p1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARADIF.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM 123
           STOP RUN.
       00123.
           DISPLAY "PARA 00123".
