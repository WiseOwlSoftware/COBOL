      *>--- conformance-case
      *> id: SR-7_2_1-p3
      *> rules: [SR-7.2.1-p3]
      *> accept: {from: 2023}
      *> files: [P3LIB.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.1: the library line is a REPLACE statement only
      *> after the REPLACING phrase of COPY makes RPL REPLACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3COPY.
       PROCEDURE DIVISION.
           COPY P3LIB REPLACING ==RPL== BY ==REPLACE==.
           QQ "R-OK".
           STOP RUN.
