      *>--- conformance-case
      *> id: perform-exception-name-twice-in-one-when-control
      *> rules: [SR-14.9.28.3-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of perform-exception-name-twice-in-one-when: the
      *> same program with two exception-names that differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFXTW-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               DISPLAY "BODY"
           WHEN EC-SIZE EC-USER-A
               DISPLAY "A"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
