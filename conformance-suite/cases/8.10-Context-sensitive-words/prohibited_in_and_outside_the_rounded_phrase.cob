      *>--- conformance-case
      *> id: prohibited_in_and_outside_the_rounded_phrase
      *> rules: [2014-SR-8.10-T1.54, SR-8.10-T3.6, DOC-A.3-14]
      *> accept: {from: 2014}
      *> requires: [A.3-14]
      *> source-format: fixed
      *>---
      *> §2023:8.10 (§2014:8.10): "If a context-sensitive word is used
      *> where the context-sensitive word is permitted in the general
      *> format, the word is treated as a keyword; otherwise it is
      *> treated as a user-defined word".
      *> PROHIBITED is a keyword in the ROUNDED phrase: 5 / 2 does not
      *> fit PIC 9 without rounding, so the size error condition exists
      *> and the receiver keeps its value (§2023:14.7.4). In the same
      *> statement it is the name of the receiver and of the dividend.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8PROW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PROHIBITED PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE PROHIBITED ROUNDED MODE IS PROHIBITED
             = PROHIBITED / 2
             ON SIZE ERROR DISPLAY "SIZE ERROR"
             NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           IF PROHIBITED = 5 DISPLAY "5" END-IF
           STOP RUN.
