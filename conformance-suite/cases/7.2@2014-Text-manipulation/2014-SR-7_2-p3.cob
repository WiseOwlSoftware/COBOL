      *>--- conformance-case
      *> id: 2014-SR-7_2-p3
      *> rules: [2014-SR-7.2-p3]
      *> files: [P3BRK.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The REPLACE statement of the library text is correct as it is
      *> written; the replacing action of the COPY takes its BY away.
      *> It is judged after that action: refused, COBOL2449.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BRK.
       PROCEDURE DIVISION.
           COPY P3BRK REPLACING ==BY== BY ==XX==.
           DISPLAY "OK".
           STOP RUN.
