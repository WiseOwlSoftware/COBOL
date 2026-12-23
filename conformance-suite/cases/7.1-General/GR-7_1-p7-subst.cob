      *>--- conformance-case
      *> id: GR-7_1-p7-subst
      *> rules: [GR-7.1-p7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.1: compilation-variable values are substituted into
      *> constant entries in text manipulation; §2023:7.2.1 step 2 b)
      *> stands before step 3, so the REPLACE finds no CV-NUM. A
      *> later reading gives 7.
       >>DEFINE CV-NUM AS 42
       >>DEFINE CV-OTHER AS 7
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       REPLACE ==CV-NUM== BY ==CV-OTHER==
               ==C-TWO== BY ==C-NEW==.
       01 C-NUM CONSTANT FROM CV-NUM.
       01 C-TWO CONSTANT FROM CV-NUM.
       PROCEDURE DIVISION.
           IF C-NUM = 42
               DISPLAY "C-NUM IS 42"
           ELSE
               DISPLAY "C-NUM IS NOT 42"
           END-IF
           IF C-NEW = 42
               DISPLAY "C-NEW IS 42"
           ELSE
               DISPLAY "C-NEW IS NOT 42"
           END-IF
           STOP RUN.
