      *>--- conformance-case
      *> id: GR-8_3_2_2-p10
      *> rules: [GR-8.3.2.2-p10, 2014-GR-8.3.1.1.1-p10]
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 p10: a class and a program cannot externalize one name.
       IDENTIFICATION DIVISION.
       CLASS-ID. K1C AS "SAME1".
       END CLASS K1C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. K1P AS "SAME1".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM K1P.
