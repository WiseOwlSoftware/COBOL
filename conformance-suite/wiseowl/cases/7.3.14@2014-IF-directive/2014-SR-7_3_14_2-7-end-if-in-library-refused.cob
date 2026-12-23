      *>--- conformance-case
      *> id: 2014-SR-7_3_14_2-7-end-if-in-library-refused
      *> rules: [2014-SR-7.3.14.2-7]
      *> files: [s4cbend7.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.14.2 SR7: "The phrases of a given IF directive
      *> shall be specified all in the same library text or all in
      *> source-text". The >>IF is in source text, its >>END-IF in
      *> library text. Control: 2002-SR-7_2_13_2-7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4M7.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE V AS 1
       >>IF V = 1
           COPY s4cbend7.
           STOP RUN.
