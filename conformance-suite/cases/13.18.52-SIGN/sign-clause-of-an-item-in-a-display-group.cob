      *>--- conformance-case
      *> id: sign-clause-of-an-item-in-a-display-group
      *> rules: [2002-SR-13.16.50.2-2, 2014-SR-13.18.52.2-2,
      *>    SR-13.18.52.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> sign-clause-of-an-item-in-a-binary-group:
      *> the group has usage display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNGRPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U USAGE DISPLAY.
           05  K PIC S9(3) SIGN IS LEADING.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
