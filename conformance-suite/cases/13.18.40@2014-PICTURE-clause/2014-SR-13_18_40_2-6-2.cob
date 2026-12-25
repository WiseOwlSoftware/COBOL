      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-6-2
      *> rules: [2014-SR-13.18.40.2-6, SR-13.18.40.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_40_2-6-3: §2014:13.18.40.2 SR6 and
      *> §2023:13.18.40.3 SR6 count the integer of a constant-name, not
      *> the name: X(N) counts as X(333), and with 57 more X the string
      *> has 63 characters, the maximum. The item has 333 + 57 = 390
      *> positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3518.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N CONSTANT AS 333.
       01  A PIC
       X(N)XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       01  L PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH(A) TO L.
           DISPLAY L.
           STOP RUN.
