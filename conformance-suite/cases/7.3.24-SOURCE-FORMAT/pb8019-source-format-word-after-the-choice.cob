      *>--- conformance-case
      *> id: pb8019-source-format-word-after-the-choice
      *> rules: [FMT-7.3.24.2, 2002-FMT-7.2.18.1,
      *>    2014-FMT-7.3.19.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:5.2.1 (§2014:5.2.1, §2002:5.2.1): the words of a general
      *> format "shall be written in the compilation group in the
      *> sequence given in the general format". The format is SOURCE
      *> FORMAT IS { FIXED | FREE } (§2023:7.3.24.2; §2014:7.3.19.1;
      *> §2002:7.2.18.1); FORMAT and IS may be left out (§2023:5.2.3),
      *> not written after the choice: refused, COBOL1911.
       >>SOURCE FORMAT FIXED IS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8019B.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
