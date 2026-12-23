      *>--- conformance-case
      *> id: GR-8_3_2_2_19-p1
      *> rules: [GR-8.3.2.2.19-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2.19: paragraph-names that differ only in leading zeros
      *> are different names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARANAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM 123
           PERFORM 00123
           PERFORM 0123
           PERFORM Ab-1
           PERFORM AB-01
           PERFORM 7
           STOP RUN.
       00123.
           DISPLAY "PARA 00123".
       123.
           DISPLAY "PARA 123".
       0123.
           DISPLAY "PARA 0123".
       aB-01.
           DISPLAY "PARA AB-01".
       aB-1.
           DISPLAY "PARA AB-1".
       07.
           DISPLAY "PARA 07".
       7.
           DISPLAY "PARA 7".
