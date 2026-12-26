      *>--- conformance-case
      *> id: exit-raising-ecuser-other-name-listed-control
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3,
      *>    SR-14.9.14.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of exit-raising-ecuser-other-name-listed: the
      *> statement has the name that the header lists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310XRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "N".
       PROCEDURE DIVISION RAISING EC-USER-M1310ONE.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING EXCEPTION
<<                 EC-USER-M1310ONE
           END-IF.
           DISPLAY "OK".
           STOP RUN.
