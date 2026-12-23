      *>--- conformance-case
      *> id: GR-8_3_2_2-p10-control
      *> rules: [GR-8.3.2.2-p10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 p10. Control of GR-8_3_2_2-p10: the two externalize
      *> different names.
       IDENTIFICATION DIVISION.
       CLASS-ID. K1C AS "SAME1".
       END CLASS K1C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. K1P AS "SAME2".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM K1P.
