      *>--- conformance-case
      *> id: SR-8_10-T2_18
      *> rules: [SR-8.10-T2.18]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.10. LC_MESSAGES as the SET keyword beside a data item
      *> of that name. An output test: the program must translate and
      *> run at 2023 and DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S09LCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LC_MESSAGES PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_MESSAGES TO USER-DEFAULT.
           DISPLAY LC_MESSAGES.
           SET LOCALE LC_MESSAGES TO SYSTEM-DEFAULT.
           DISPLAY LC_MESSAGES.
           STOP RUN.
